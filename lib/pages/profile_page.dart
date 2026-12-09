import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../main.dart';
import '../models/auth_manager.dart';
import '../models/like_manager.dart';
import '../models/player_manager.dart';
import '../models/playlist_manager.dart';
import 'like_pages.dart';
import 'taste_picker_page.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final themeManager = context.watch<ThemeManager>();
    final auth = context.watch<AuthManager>();
    final likes = context.watch<LikeManager>();
    final playlists = context.watch<PlaylistManager>();
    final player = context.watch<PlayerManager>();

    final isDark = themeManager.isDark;
    final cardColor = isDark ? const Color(0xFF1E1E1E) : Colors.white;
    final textPrimary = isDark ? Colors.white : const Color(0xFF112022);
    const teal = Color(0xFF4B8E96);

    final initial = auth.displayName.isNotEmpty
        ? auth.displayName.substring(0, 1).toUpperCase()
        : 'D';

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 120),
        children: [
          Text(
            'Profil',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              color: textPrimary,
              letterSpacing: -0.4,
            ),
          ),
          const SizedBox(height: 20),

          // Kartu Profil Akun
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(18),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 34,
                  backgroundColor: teal.withValues(alpha: 0.16),
                  child: Text(
                    initial,
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                      color: teal,
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        auth.displayName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: textPrimary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        auth.email.isNotEmpty
                            ? auth.email
                            : 'Dimusic Listener',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13,
                          color: Color(0xFF93989D),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: auth.isGuest
                              ? Colors.grey.withValues(alpha: 0.16)
                              : teal.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          auth.isGuest
                              ? 'Mode Tamu (Guest)'
                              : 'Dimusic Member',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: auth.isGuest
                                ? const Color(0xFF93989D)
                                : teal,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Statistik Aktivitas Musik
          Row(
            children: [
              Expanded(
                child: _StatCard(
                  label: 'Disukai',
                  value: '${likes.likedSongs.length}',
                  icon: Icons.favorite_rounded,
                  iconColor: const Color(0xFFE53935),
                  cardColor: cardColor,
                  textColor: textPrimary,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _StatCard(
                  label: 'Playlist',
                  value: '${playlists.playlists.length}',
                  icon: Icons.queue_music_rounded,
                  iconColor: teal,
                  cardColor: cardColor,
                  textColor: textPrimary,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _StatCard(
                  label: 'Diputar',
                  value: '${player.recentlyPlayed.length}',
                  icon: Icons.history_rounded,
                  iconColor: Colors.amber.shade700,
                  cardColor: cardColor,
                  textColor: textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Artis Favorit Pilihan Akun
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.04),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Selera Artis Favorit',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: textPrimary,
                      ),
                    ),
                    TextButton(
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              const TastePickerPage(isOnboarding: false),
                        ),
                      ),
                      child: const Text(
                        'Ubah',
                        style: TextStyle(
                          color: teal,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: auth.favoriteArtists
                      .map(
                        (artist) => Chip(
                          label: Text(
                            artist,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: teal,
                            ),
                          ),
                          backgroundColor: teal.withValues(alpha: 0.14),
                          side: BorderSide.none,
                          visualDensity: VisualDensity.compact,
                        ),
                      )
                      .toList(),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          // Menu Pengaturan & Akun
          Container(
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.04),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Column(
              children: [
                SwitchListTile(
                  secondary: Icon(
                    isDark
                        ? Icons.nightlight_round
                        : Icons.wb_sunny_rounded,
                    color: isDark ? Colors.white70 : Colors.amber,
                  ),
                  title: Text(
                    'Mode Gelap',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: textPrimary,
                    ),
                  ),
                  subtitle: Text(
                    isDark ? 'Tema gelap aktif' : 'Tema terang aktif',
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF93989D),
                    ),
                  ),
                  activeThumbColor: teal,
                  value: isDark,
                  onChanged: (_) => themeManager.toggleTheme(),
                ),
                Divider(height: 1, color: Colors.grey.withValues(alpha: 0.15)),
                ListTile(
                  leading: const Icon(
                    Icons.favorite_outline_rounded,
                    color: Color(0xFFE53935),
                  ),
                  title: Text(
                    'Lagu Disukai',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: textPrimary,
                    ),
                  ),
                  subtitle: Text(
                    '${likes.likedSongs.length} lagu tersimpan',
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF93989D),
                    ),
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const LikePage()),
                  ),
                ),
                Divider(height: 1, color: Colors.grey.withValues(alpha: 0.15)),
                ListTile(
                  leading: const Icon(Icons.info_outline_rounded, color: teal),
                  title: Text(
                    'Tentang Dimusic',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: textPrimary,
                    ),
                  ),
                  subtitle: const Text(
                    'Versi 1.0.0 · YouTube Music & LRCLIB',
                    style: TextStyle(
                      fontSize: 12,
                      color: Color(0xFF93989D),
                    ),
                  ),
                ),
                Divider(height: 1, color: Colors.grey.withValues(alpha: 0.15)),
                ListTile(
                  leading: const Icon(Icons.logout_rounded, color: Colors.red),
                  title: Text(
                    auth.isGuest
                        ? 'Masuk / Daftar Akun'
                        : 'Keluar / Ganti Akun',
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      color: Colors.red,
                    ),
                  ),
                  onTap: () async {
                    await player.stop();
                    likes.setActiveAccount(null);
                    playlists.setActiveAccount(null);
                    auth.signOut();
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color iconColor;
  final Color cardColor;
  final Color textColor;

  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.iconColor,
    required this.cardColor,
    required this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(icon, color: iconColor, size: 22),
          const SizedBox(height: 6),
          Text(
            value,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: textColor,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              color: Color(0xFF93989D),
            ),
          ),
        ],
      ),
    );
  }
}
