import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../components/snackbar.dart';
import '../../shared/constants.dart';

class AboutPage extends ConsumerStatefulWidget {
  const AboutPage({super.key});

  @override
  ConsumerState<AboutPage> createState() => _AboutPageState();
}

class _AboutPageState extends ConsumerState<AboutPage> {
  static const _ink = Color(0xFF202124);
  static const _muted = Color(0xFF73777D);
  static const _glassBorder = Color(0xBFFFFFFF);
  static const _website = 'https://kyzun-sosial-media.my.id';
  static const _email = 'kyzunnochlant@gmail.com';
  static const _tiktok = 'https://www.tiktok.com/@kyzunbtrfly';
  static const _source = 'https://github.com/Harish-Srinivas-07/hivefy';

  late final ScrollController _scrollController;
  bool _isTitleCollapsed = false;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController()
      ..addListener(() {
        final collapsed = _scrollController.hasClients &&
            _scrollController.offset > 100;
        if (collapsed != _isTitleCollapsed && mounted) {
          setState(() => _isTitleCollapsed = collapsed);
        }
      });
    _loadPackageInfo();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadPackageInfo() async {
    try {
      final info = await PackageInfo.fromPlatform();
      if (mounted) setState(() => packageInfo = info);
    } catch (error) {
      debugPrint('Unable to read app package information: $error');
    }
  }

  Future<void> _open(String value, {bool isEmail = false}) async {
    final uri = isEmail ? Uri(scheme: 'mailto', path: value) : Uri.parse(value);
    try {
      final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!opened && mounted) {
        info('Cannot open: $value', Severity.error);
      }
    } catch (error) {
      debugPrint('Unable to open $value: $error');
      if (mounted) info('Cannot open: $value', Severity.error);
    }
  }

  Widget _glassCard({required Widget child, EdgeInsets padding = const EdgeInsets.all(16)}) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 13, sigmaY: 13),
        child: Container(
          width: double.infinity,
          padding: padding,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.58),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: _glassBorder, width: 1.1),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.045),
                blurRadius: 22,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: child,
        ),
      ),
    );
  }

  Widget _sectionTitle(String title, [String? subtitle]) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(color: _ink, fontSize: 18, fontWeight: FontWeight.w700)),
          if (subtitle != null) ...[
            const SizedBox(height: 3),
            Text(subtitle, style: const TextStyle(color: _muted, fontSize: 13)),
          ],
        ],
      ),
    );
  }

  Widget _metadataRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 94,
            child: Text(label.toUpperCase(), style: const TextStyle(color: _muted, fontSize: 10, fontWeight: FontWeight.w700, letterSpacing: 1.0)),
          ),
          const SizedBox(width: 10),
          Expanded(child: SelectableText(value, style: const TextStyle(color: _ink, fontSize: 13, fontWeight: FontWeight.w600))),
        ],
      ),
    );
  }

  Widget _contactTile({required IconData icon, required String title, required String detail, required VoidCallback onTap}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(17),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 11),
            child: Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.72),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: Colors.white),
                  ),
                  child: Icon(icon, color: _ink, size: 20),
                ),
                const SizedBox(width: 13),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: const TextStyle(color: _ink, fontSize: 14, fontWeight: FontWeight.w700)),
                      const SizedBox(height: 3),
                      Text(detail, style: const TextStyle(color: _muted, fontSize: 12), maxLines: 1, overflow: TextOverflow.ellipsis),
                    ],
                  ),
                ),
                const Icon(Icons.open_in_new_rounded, color: _muted, size: 17),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final version = '${packageInfo.version} (${packageInfo.buildNumber})';
    return Scaffold(
      backgroundColor: const Color(0xFFF1F2F3),
      body: Stack(
        children: [
          const Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFFF8F9FA), Color(0xFFE9EBED), Color(0xFFF5F6F7)],
                ),
              ),
            ),
          ),
          Positioned(top: -90, right: -80, child: _lightOrb(220)),
          Positioned(top: 360, left: -120, child: _lightOrb(250)),
          CustomScrollView(
            controller: _scrollController,
            physics: const BouncingScrollPhysics(),
            slivers: [
              SliverAppBar(
                pinned: true,
                elevation: 0,
                scrolledUnderElevation: 0,
                backgroundColor: const Color(0xFFF1F2F3).withValues(alpha: 0.72),
                surfaceTintColor: Colors.transparent,
                leading: const BackButton(color: _ink),
                title: AnimatedOpacity(
                  duration: const Duration(milliseconds: 180),
                  opacity: _isTitleCollapsed ? 1 : 0,
                  child: const Text('About AURÉ', style: TextStyle(color: _ink, fontWeight: FontWeight.w700)),
                ),
                expandedHeight: 118,
                flexibleSpace: FlexibleSpaceBar(
                  background: const Align(
                    alignment: Alignment.bottomLeft,
                    child: Padding(
                      padding: EdgeInsets.only(left: 22, bottom: 18),
                      child: Text('About AURÉ', style: TextStyle(color: _ink, fontSize: 30, fontWeight: FontWeight.w800, letterSpacing: -0.8)),
                    ),
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(18, 14, 18, 120),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    _glassCard(
                      child: Column(
                        children: [
                          Container(
                            width: 76,
                            height: 76,
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.82),
                              borderRadius: BorderRadius.circular(25),
                              border: Border.all(color: Colors.white, width: 1.5),
                              boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 18, offset: const Offset(0, 7))],
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(23),
                              child: Image.asset('assets/icons/aure_logo.png', fit: BoxFit.cover),
                            ),
                          ),
                          const SizedBox(height: 12),
                          const Text('AURÉ', style: TextStyle(color: _ink, fontSize: 25, fontWeight: FontWeight.w800, letterSpacing: 2.2)),
                          const SizedBox(height: 4),
                          const Text('MUSIC WITHOUT LIMITS', style: TextStyle(color: _muted, fontSize: 10, fontWeight: FontWeight.w700, letterSpacing: 2.0)),
                          const SizedBox(height: 20),
                          const Divider(height: 1, color: Color(0x55FFFFFF)),
                          const SizedBox(height: 8),
                          _metadataRow('Version', version),
                          _metadataRow('Package', packageInfo.packageName),
                          _metadataRow('Signature', packageInfo.buildSignature.isNotEmpty ? packageInfo.buildSignature : 'Not available'),
                          _metadataRow('Installer', packageInfo.installerStore ?? 'Unknown'),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    _sectionTitle('Connect with AURÉ', 'Official contact and social channels'),
                    _glassCard(
                      child: Column(
                        children: [
                          _contactTile(icon: Icons.alternate_email_rounded, title: 'Email', detail: _email, onTap: () => _open(_email, isEmail: true)),
                          _contactTile(icon: Icons.language_rounded, title: 'Website', detail: _website, onTap: () => _open(_website)),
                          _contactTile(icon: Icons.music_note_rounded, title: 'TikTok', detail: '@kyzunbtrfly', onTap: () => _open(_tiktok)),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    _sectionTitle('Open-source credits', 'Original project and its developer'),
                    _glassCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Built on the Hivefy open-source project', style: TextStyle(color: _ink, fontSize: 14, fontWeight: FontWeight.w700)),
                          const SizedBox(height: 5),
                          const Text('Original project by Harish Srinivas. Original license and attribution are retained in this source distribution.', style: TextStyle(color: _muted, fontSize: 12, height: 1.45)),
                          const SizedBox(height: 12),
                          OutlinedButton.icon(
                            onPressed: () => _open(_source),
                            icon: const Icon(Icons.open_in_new_rounded, size: 16),
                            label: const Text('View original source'),
                            style: OutlinedButton.styleFrom(foregroundColor: _ink, side: const BorderSide(color: Color(0x99FFFFFF)), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    const Center(child: Text('AURÉ · Free music, for everyone.', style: TextStyle(color: _muted, fontSize: 11, letterSpacing: 0.3))),
                  ]),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  static Widget _lightOrb(double size) => IgnorePointer(
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(colors: [Colors.white.withValues(alpha: 0.85), Colors.white.withValues(alpha: 0)]),
          ),
        ),
      );
}
