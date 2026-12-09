import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/auth_manager.dart';

class TastePickerPage extends StatefulWidget {
  final bool isOnboarding;
  const TastePickerPage({super.key, this.isOnboarding = true});

  @override
  State<TastePickerPage> createState() => _TastePickerPageState();
}

class _TastePickerPageState extends State<TastePickerPage> {
  static const List<Map<String, dynamic>> _artistChoices = [
    {
      'name': 'Tulus',
      'image':
          'https://yt3.googleusercontent.com/h8P1jEIZLM8lkMxNA6Nbq98b43wcqllJSNmcZTCRPAB-F6rG_0Nqw5w7fwou0PN1QGwSW5viwWD5NV0=w544-h544-p-l90-rj',
      'color': Color(0xFFD8F3DC),
    },
    {
      'name': 'Lyodra',
      'image':
          'https://yt3.googleusercontent.com/fX1X2u4D_p36NXWXqmOJneksx8UuAC4YaZGU4IKShOMX4NtaA3CCKyMoFDh4B3WHEIjL6fg7Z4zwb0s=w544-h544-p-l90-rj',
      'color': Color(0xFFFFDDE4),
    },
    {
      'name': 'NIKI',
      'image':
          'https://yt3.googleusercontent.com/gKAVVgmPq8rRVjGXzkiaSxnHjfBdOBbl3kf1Nz2cel7vobVD5yzSVPE-Xr4c3brFq2nZ9xbbloRbPg=w544-h544-p-l90-rj',
      'color': Color(0xFFE2DCF7),
    },
    {
      'name': 'Pamungkas',
      'image':
          'https://yt3.googleusercontent.com/taxtgIghV9GbhxPOJ2_Utqh8T72EEBcGynoNX2dw9z-sSurU2GIW7vEM06ZYHJLOtcIOXvQZTpkfoJc=w544-h544-p-l90-rj',
      'color': Color(0xFFD1E8E2),
    },
    {
      'name': 'Mahalini',
      'image':
          'https://yt3.googleusercontent.com/VdgLqr3Sno_U1IXj9qzk43azloCsjBeDy6MpFjfD8kMmco0AeL81qow0cpHynDfpaVlujCY11O7QO4d6=w544-h544-p-l90-rj',
      'color': Color(0xFFFFE5D9),
    },
    {
      'name': 'Tiara Andini',
      'image':
          'https://lh3.googleusercontent.com/gYD0RV885nA7hEE9gMEZyiB-aqbiOugfsXaVChO4zBXtOqzKsiiVFGBZin01zDizrp_LeBELRrSuRw=w544-h544-p-l90-rj',
      'color': Color(0xFFD0F4DE),
    },
    {
      'name': 'Taylor Swift',
      'image': '',
      'color': Color(0xFFE8DFF5),
    },
    {
      'name': 'LANY',
      'image': '',
      'color': Color(0xFFDAEAF6),
    },
    {
      'name': 'Hindia',
      'image': '',
      'color': Color(0xFFFCE1E4),
    },
    {
      'name': 'Bernadya',
      'image': '',
      'color': Color(0xFFFCF4DD),
    },
  ];

  late final List<String> _selected;

  @override
  void initState() {
    super.initState();
    final auth = context.read<AuthManager>();
    final existing = widget.isOnboarding
        ? (auth.currentUser?.favoriteArtists ?? const <String>[])
        : auth.favoriteArtists;
    _selected = List.of(existing);
  }

  void _toggleArtist(String name) {
    setState(() {
      if (_selected.contains(name)) {
        _selected.remove(name);
      } else {
        if (_selected.length >= 6) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Maksimal pilih 6 artis favorit.'),
              duration: Duration(seconds: 2),
            ),
          );
          return;
        }
        _selected.add(name);
      }
    });
  }

  void _save() {
    context.read<AuthManager>().setFavoriteArtists(_selected);
    if (!widget.isOnboarding && mounted) {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthManager>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardColor = isDark ? const Color(0xFF1E1E1E) : Colors.white;
    final textPrimary = isDark ? Colors.white : const Color(0xFF112022);
    const teal = Color(0xFF4B8E96);

    return Scaffold(
      appBar: widget.isOnboarding
          ? null
          : AppBar(title: const Text('Selera Musik Kamu')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (widget.isOnboarding) ...[
                Text(
                  'Halo, ${auth.firstName}!',
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: teal,
                  ),
                ),
                const SizedBox(height: 6),
              ],
              Text(
                'Pilih Artis Favoritmu',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  color: textPrimary,
                  letterSpacing: -0.4,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Pilih minimal 2 penyanyi (maksimal 6) agar beranda Dimusic menampilkan lagu sesuai seleramu.',
                style: TextStyle(
                  fontSize: 13,
                  color: Color(0xFF93989D),
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 18),
              Expanded(
                child: GridView.builder(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 1.55,
                  ),
                  itemCount: _artistChoices.length,
                  itemBuilder: (_, index) {
                    final item = _artistChoices[index];
                    final name = item['name'] as String;
                    final image = item['image'] as String;
                    final color = item['color'] as Color;
                    final isSelected = _selected.contains(name);

                    return Material(
                      color: isSelected
                          ? teal.withValues(alpha: isDark ? 0.25 : 0.14)
                          : cardColor,
                      borderRadius: BorderRadius.circular(14),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(14),
                        onTap: () => _toggleArtist(name),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: isSelected
                                  ? teal
                                  : Colors.grey.withValues(alpha: 0.18),
                              width: isSelected ? 2 : 1,
                            ),
                          ),
                          child: Row(
                            children: [
                              ClipOval(
                                child: image.isNotEmpty
                                    ? Image.network(
                                        image,
                                        width: 44,
                                        height: 44,
                                        fit: BoxFit.cover,
                                        errorBuilder: (_, __, ___) =>
                                            CircleAvatar(
                                          radius: 22,
                                          backgroundColor: color,
                                          child: Text(
                                            name.substring(0, 1),
                                            style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                              color: Color(0xFF112022),
                                            ),
                                          ),
                                        ),
                                      )
                                    : CircleAvatar(
                                        radius: 22,
                                        backgroundColor: color,
                                        child: Text(
                                          name.substring(0, 1),
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            color: Color(0xFF112022),
                                          ),
                                        ),
                                      ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  name,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: isSelected
                                        ? FontWeight.w700
                                        : FontWeight.w600,
                                    color: textPrimary,
                                  ),
                                ),
                              ),
                              if (isSelected)
                                const Icon(
                                  Icons.check_circle_rounded,
                                  color: teal,
                                  size: 20,
                                ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: teal,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  onPressed: _selected.length >= 2 ? _save : null,
                  child: Text(
                    _selected.length >= 2
                        ? 'Simpan & Mulai (${_selected.length} dipilih)'
                        : 'Pilih minimal 2 artis (${_selected.length}/2)',
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              if (widget.isOnboarding)
                Center(
                  child: TextButton(
                    onPressed: () {
                      context
                          .read<AuthManager>()
                          .setFavoriteArtists(AuthManager.defaultArtists);
                    },
                    child: const Text(
                      'Lewati, pakai rekomendasi default',
                      style: TextStyle(color: Color(0xFF93989D), fontSize: 13),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
