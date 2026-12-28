import 'package:material_ui/material_ui.dart';
import '../models/social_models.dart';
import '../theme/app_theme.dart';

/// Interactive chat & collaboration messages screen with peer selection,
/// message input, and send button.
class MessagesScreen extends StatefulWidget {
  final String currentUserName;
  final List<ChatMessageModel> messages;
  final String? initialPeer;
  final void Function(String peerName, String text) onSendMessage;

  const MessagesScreen({
    super.key,
    required this.currentUserName,
    required this.messages,
    this.initialPeer,
    required this.onSendMessage,
  });

  @override
  State<MessagesScreen> createState() => _MessagesScreenState();
}

class _MessagesScreenState extends State<MessagesScreen> {
  final _inputController = TextEditingController();
  late String _selectedPeer;

  @override
  void initState() {
    super.initState();
    _selectedPeer = widget.initialPeer ?? 'Arun Kumar';
  }

  @override
  void dispose() {
    _inputController.dispose();
    super.dispose();
  }

  void _send() {
    final text = _inputController.text.trim();
    if (text.isEmpty) return;
    widget.onSendMessage(_selectedPeer, text);
    _inputController.clear();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final peers = <String>{
      'Arun Kumar',
      'Priya S',
      'Rahul M',
      'Maya Lin',
      if (widget.initialPeer != null) widget.initialPeer!,
      ...widget.messages.map((m) => m.peerName),
    }.toList();

    final thread = widget.messages
        .where((m) => m.peerName == _selectedPeer)
        .toList()
      ..sort((a, b) => a.timestamp.compareTo(b.timestamp));

    return Scaffold(
      backgroundColor: AppTheme.bgPage,
      appBar: AppBar(title: const Text('Messages')),
      body: Column(
        children: [
          Container(
            color: AppTheme.bgSurface,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: peers.map((peer) {
                  final active = peer == _selectedPeer;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(peer),
                      selected: active,
                      selectedColor: AppTheme.pinkSoft,
                      labelStyle: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: active ? AppTheme.pinkAccent : AppTheme.textSecondary,
                      ),
                      onSelected: (_) => setState(() => _selectedPeer = peer),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
          const Divider(height: 1, color: AppTheme.borderSoft),
          Expanded(
            child: thread.isEmpty
                ? Center(
                    child: Text(
                      'Start chatting with $_selectedPeer!',
                      style: const TextStyle(color: AppTheme.textSecondary),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: thread.length,
                    itemBuilder: (_, idx) {
                      final msg = thread[idx];
                      final isMe = msg.sender == widget.currentUserName;
                      return Align(
                        alignment: isMe
                            ? Alignment.centerRight
                            : Alignment.centerLeft,
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 10,
                          ),
                          constraints: const BoxConstraints(maxWidth: 280),
                          decoration: BoxDecoration(
                            gradient: isMe ? AppTheme.primaryGradient : null,
                            color: isMe ? null : AppTheme.bgSurface,
                            borderRadius: BorderRadius.circular(16),
                            border: isMe
                                ? null
                                : Border.all(color: AppTheme.borderSoft),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                msg.text,
                                style: TextStyle(
                                  fontSize: 13.5,
                                  color: isMe
                                      ? Colors.white
                                      : AppTheme.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${msg.timestamp.hour.toString().padLeft(2, '0')}:${msg.timestamp.minute.toString().padLeft(2, '0')}',
                                style: TextStyle(
                                  fontSize: 10.5,
                                  color: isMe
                                      ? Colors.white70
                                      : AppTheme.textMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
          SafeArea(
            top: false,
            child: Container(
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
              decoration: const BoxDecoration(
                color: AppTheme.bgSurface,
                border: Border(top: BorderSide(color: AppTheme.borderSoft)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _inputController,
                      onSubmitted: (_) => _send(),
                      decoration: InputDecoration(
                        hintText: 'Message $_selectedPeer...',
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: _send,
                    child: const Icon(Icons.send, size: 18),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
