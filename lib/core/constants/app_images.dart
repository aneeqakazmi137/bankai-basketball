/// Bundled basketball photographs and the lookups that map app data to them.
///
/// All photos are local WebP files. They are cropped to 3:2 for banners and
/// 4:3 for tiles, and they total about 650 KB.
abstract final class AppImages {
  static const String _photos = 'assets/images/photos';

  static const String welcomeHero = '$_photos/welcome_hero.webp';
  static const String homeHero = '$_photos/home_hero.webp';
  static const String courtBanner = '$_photos/court_banner.webp';

  static const Map<String, String> _positionPhotos = {
    'PG': '$_photos/position_pg.webp',
    'SG': '$_photos/position_sg.webp',
    'SF': '$_photos/position_sf.webp',
    'PF': '$_photos/position_pf.webp',
    'C': '$_photos/position_c.webp',
  };

  static const Map<String, String> _categoryPhotos = {
    'ball_handling': '$_photos/ball_handling.webp',
    'shooting': '$_photos/shooting.webp',
    'finishing': '$_photos/finishing.webp',
    'passing': '$_photos/passing.webp',
    'footwork': '$_photos/footwork.webp',
    'defense': '$_photos/defense.webp',
    'athleticism': '$_photos/athleticism.webp',
    'conditioning': '$_photos/conditioning.webp',
    'mixed': '$_photos/court_banner.webp',
  };

  /// Photo for a stored position code such as `PG`, or a court banner.
  static String forPosition(String? code) {
    if (code == null) return courtBanner;
    return _positionPhotos[code.toUpperCase()] ?? courtBanner;
  }

  /// Photo for a skill category id such as `ball_handling`, or a court banner.
  static String forCategory(String? categoryId) {
    if (categoryId == null) return courtBanner;
    return _categoryPhotos[categoryId.toLowerCase()] ?? courtBanner;
  }
}
