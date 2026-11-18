import 'package:flutter/material.dart';

/// Daftar emoji yang bisa dipilih di [showEmojiPickerSheet] — mencakup
/// beberapa kategori informal (wajah/smiley, tangan, hati, perayaan/objek,
/// alam/hewan, makanan) seperti keyboard emoji di HP/laptop.
const List<String> _daftarEmoji = [
  // Wajah / smiley
  '😀', '😃', '😄', '😁', '😆', '😅', '🤣', '😂', '🙂', '🙃',
  '😉', '😊', '😇', '🥰', '😍', '🤩', '😘', '😗', '😚', '😙',
  '😋', '😛', '😜', '🤪', '😝', '🤑', '🤗', '🤭', '🤫', '🤔',
  '🤐', '🤨', '😐', '😑', '😶', '😏', '😒', '🙄', '😬', '🤥',
  '😌', '😔', '😪', '🤤', '😴', '😷', '🤒', '🤕', '🤢', '🤮',
  '🥳', '🥺', '😢', '😭', '😤', '😠', '😡', '🤬', '😨', '😰',
  '😥', '😓', '🥶', '🥵', '😱', '😳', '🤯', '😇', '🤠', '🥸',

  // Tangan / gestur
  '👍', '👎', '👏', '🙌', '🙏', '👋', '🤝', '💪', '✌️', '🤞',
  '🤟', '🤘', '👌', '🤙', '👉', '👈', '☝️', '👆', '👇', '✊',
  '👊', '🤛', '🤜', '💅', '🤳',

  // Hati
  '❤️', '🧡', '💛', '💚', '💙', '💜', '🖤', '🤍', '🤎', '💔',
  '❣️', '💕', '💞', '💓', '💗', '💖', '💘', '💝',

  // Perayaan / objek
  '🎉', '🎊', '🎈', '🎁', '🏆', '🥇', '🔥', '✨', '⭐', '🌟',
  '💯', '✅', '❌', '❓', '❗', '💤', '💡', '📚', '✏️', '🕐',

  // Alam / hewan
  '🐶', '🐱', '🐭', '🐹', '🐰', '🦊', '🐻', '🐼', '🐨', '🐯',
  '🦁', '🐮', '🐷', '🐸', '🐵', '🐔', '🐧', '🐦', '🦋', '🐢',
  '🌸', '🌻', '🌈', '☀️', '🌙', '⚡', '☔', '❄️',

  // Makanan
  '🍎', '🍌', '🍇', '🍉', '🍓', '🍒', '🍕', '🍔', '🍟', '🍩',
  '🍪', '🍫', '🍭', '🍰', '🎂', '☕', '🧋', '🍜', '🍚', '🍱',
];

/// Menampilkan bottom sheet berisi grid emoji lengkap (mirip keyboard emoji
/// HP/laptop) untuk dipilih. Mengembalikan emoji yang dipilih (String), atau
/// null kalau sheet ditutup tanpa memilih.
Future<String?> showEmojiPickerSheet(BuildContext context) {
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
    ),
    builder: (context) {
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  const SizedBox(width: 16),
                  const Expanded(
                    child: Text(
                      'Pilih Emoji',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const Divider(height: 1),
              SizedBox(
                height: 320,
                child: GridView.count(
                  padding: const EdgeInsets.all(12),
                  crossAxisCount: 8,
                  children: _daftarEmoji.map((emoji) {
                    return InkWell(
                      borderRadius: BorderRadius.circular(8),
                      onTap: () => Navigator.pop(context, emoji),
                      child: Center(
                        child: Text(emoji, style: const TextStyle(fontSize: 22)),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}
