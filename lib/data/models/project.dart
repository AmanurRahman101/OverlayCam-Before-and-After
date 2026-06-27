import '../../core/constants/app_constants.dart';
import 'photo.dart';

/// A user-created tracking project (e.g. "Gym Progress", "Kitchen Renovation").
///
/// [photos] is a derived/hydrated list loaded from the photos table; it is not
/// persisted on the project row itself.
class Project {
  final int? id;
  final String name;
  final DateTime createdAt;
  final List<Photo> photos;

  const Project({
    this.id,
    required this.name,
    required this.createdAt,
    this.photos = const [],
  });

  /// The baseline photo used for the ghost overlay (earliest taken), or null
  /// if the project has no photos yet.
  Photo? get baselinePhoto => photos.isNotEmpty ? photos.first : null;

  int get photoCount => photos.length;

  Project copyWith({
    int? id,
    String? name,
    DateTime? createdAt,
    List<Photo>? photos,
  }) {
    return Project(
      id: id ?? this.id,
      name: name ?? this.name,
      createdAt: createdAt ?? this.createdAt,
      photos: photos ?? this.photos,
    );
  }

  /// Column names for the projects table.
  static const String colId = 'id';
  static const String colName = 'name';
  static const String colCreatedAt = 'created_at';

  /// SQL to create the projects table.
  static const String createTableSql = '''
    CREATE TABLE ${AppConstants.tableProjects} (
      $colId INTEGER PRIMARY KEY AUTOINCREMENT,
      $colName TEXT NOT NULL,
      $colCreatedAt INTEGER NOT NULL
    )
  ''';

  /// Maps to a DB row. Note: [photos] are stored separately, so they are not
  /// included here.
  Map<String, Object?> toMap() {
    return {
      if (id != null) colId: id,
      colName: name,
      colCreatedAt: createdAt.millisecondsSinceEpoch,
    };
  }

  factory Project.fromMap(
    Map<String, Object?> map, {
    List<Photo> photos = const [],
  }) {
    return Project(
      id: map[colId] as int?,
      name: map[colName] as String,
      createdAt:
          DateTime.fromMillisecondsSinceEpoch(map[colCreatedAt] as int),
      photos: photos,
    );
  }
}
