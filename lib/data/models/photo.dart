import '../../core/constants/app_constants.dart';

/// A single progress photo belonging to a [Project].
///
/// [filePath] points to a file in the app's local storage directory. Photos are
/// ordered by [createdAt]; the earliest one is used as the "ghost" baseline
/// overlay in the camera view.
class Photo {
  final int? id;
  final int projectId;
  final String filePath;
  final DateTime createdAt;

  const Photo({
    this.id,
    required this.projectId,
    required this.filePath,
    required this.createdAt,
  });

  Photo copyWith({
    int? id,
    int? projectId,
    String? filePath,
    DateTime? createdAt,
  }) {
    return Photo(
      id: id ?? this.id,
      projectId: projectId ?? this.projectId,
      filePath: filePath ?? this.filePath,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  /// Column names for the photos table.
  static const String colId = 'id';
  static const String colProjectId = 'project_id';
  static const String colFilePath = 'file_path';
  static const String colCreatedAt = 'created_at';

  /// SQL to create the photos table. Kept alongside the model so the schema
  /// stays in sync with the fields.
  static const String createTableSql = '''
    CREATE TABLE ${AppConstants.tablePhotos} (
      $colId INTEGER PRIMARY KEY AUTOINCREMENT,
      $colProjectId INTEGER NOT NULL,
      $colFilePath TEXT NOT NULL,
      $colCreatedAt INTEGER NOT NULL,
      FOREIGN KEY ($colProjectId) REFERENCES ${AppConstants.tableProjects}(id)
        ON DELETE CASCADE
    )
  ''';

  Map<String, Object?> toMap() {
    return {
      if (id != null) colId: id,
      colProjectId: projectId,
      colFilePath: filePath,
      colCreatedAt: createdAt.millisecondsSinceEpoch,
    };
  }

  factory Photo.fromMap(Map<String, Object?> map) {
    return Photo(
      id: map[colId] as int?,
      projectId: map[colProjectId] as int,
      filePath: map[colFilePath] as String,
      createdAt:
          DateTime.fromMillisecondsSinceEpoch(map[colCreatedAt] as int),
    );
  }
}
