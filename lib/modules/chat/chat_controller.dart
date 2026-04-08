import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../core/services/supabase_service.dart';

class ChatMessage {
  final String id;
  final String senderId;
  final String text;
  final bool isSystem;
  final DateTime createdAt;
  final String senderNom;
  final String senderPrenom;

  ChatMessage({
    required this.id,
    required this.senderId,
    required this.text,
    this.isSystem = false,
    required this.createdAt,
    required this.senderNom,
    required this.senderPrenom,
  });

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    // Sometimes the nested query returns a list, sometimes a single object
    Map<String, dynamic>? membre;
    if (json['membres'] != null) {
      if (json['membres'] is List && (json['membres'] as List).isNotEmpty) {
        membre = (json['membres'] as List).first;
      } else if (json['membres'] is Map) {
        membre = json['membres'] as Map<String, dynamic>;
      }
    }

    return ChatMessage(
      id: json['id'] as String,
      senderId: json['sender_id'] as String? ?? '',
      text: json['text'] as String,
      isSystem: json['is_system'] as bool? ?? false,
      createdAt: DateTime.parse(json['created_at'] as String),
      senderNom: membre?['nom'] as String? ?? 'Inconnu',
      senderPrenom: membre?['prenom'] as String? ?? '',
    );
  }
}

class ChatController extends GetxController {
  final messages = <ChatMessage>[].obs;
  final isLoading = false.obs;
  final currentUserId = RxnString();

  RealtimeChannel? _chatChannel;

  @override
  void onInit() {
    super.onInit();
    _loadCurrentUser();
    loadMessages();
    _setupRealtime();
  }

  @override
  void onClose() {
    _chatChannel?.unsubscribe();
    super.onClose();
  }

  Future<void> _loadCurrentUser() async {
    final user = SupabaseService.currentUser;
    if (user != null) {
      final res = await SupabaseService.client
          .from('membres')
          .select('id')
          .eq('user_id', user.id)
          .maybeSingle();
      if (res != null) {
        currentUserId.value = res['id'] as String;
      }
    }
  }

  Future<void> loadMessages() async {
    try {
      isLoading.value = true;
      final response = await SupabaseService.client
          .from('messages')
          .select('*, membres(nom, prenom)')
          .order('created_at', ascending: false)
          .limit(100);

      messages.value = (response as List)
          .map((e) => ChatMessage.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      print('Erreur chargement messages : $e');
    } finally {
      isLoading.value = false;
    }
  }

  void _setupRealtime() {
    _chatChannel = SupabaseService.client
        .channel('public:messages')
        .onPostgresChanges(
          event: PostgresChangeEvent.insert,
          schema: 'public',
          table: 'messages',
          callback: (payload) async {
            // Reload the specific new message to get the sender's relation data
            final newId = payload.newRecord['id'];
            final res = await SupabaseService.client
                .from('messages')
                .select('*, membres(nom, prenom)')
                .eq('id', newId)
                .maybeSingle();

            if (res != null) {
              final msg = ChatMessage.fromJson(res);
              messages.insert(0, msg);
            }
          },
        )
        .subscribe();
  }

  Future<void> sendMessage(String text) async {
    final t = text.trim();
    final uId = currentUserId.value;
    if (t.isEmpty || uId == null) return;

    // Optimistic UI update
    final tempId = DateTime.now().millisecondsSinceEpoch.toString();
    final tempMsg = ChatMessage(
      id: tempId,
      senderId: uId,
      text: t,
      isSystem: false,
      createdAt: DateTime.now(),
      senderNom: SupabaseService.currentUser?.userMetadata?['nom'] ?? 'Moi',
      senderPrenom: '',
    );
    messages.insert(0, tempMsg);

    try {
      final response = await SupabaseService.client
          .from('messages')
          .insert({'sender_id': uId, 'text': t, 'is_system': false})
          .select('id')
          .single();

      // Update tempId with real ID from DB silently
      final realId = response['id'];
      final index = messages.indexWhere((m) => m.id == tempId);
      if (index != -1) {
        messages[index] = ChatMessage(
          id: realId,
          senderId: tempMsg.senderId,
          text: tempMsg.text,
          isSystem: false,
          createdAt: tempMsg.createdAt,
          senderNom: tempMsg.senderNom,
          senderPrenom: tempMsg.senderPrenom,
        );
      }
    } catch (e) {
      // Revert if error
      messages.removeWhere((m) => m.id == tempId);
      print('Erreur sendMessage: $e');
      Get.snackbar('Erreur', 'Impossible d\'envoyer le message');
    }
  }
}
