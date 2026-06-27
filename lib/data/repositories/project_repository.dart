import 'package:sqflite/sqflite.dart';

import '../../core/constants/app_constants.dart';
import '../local/database_helper.dart';
import '../models/photo.dart';
import '../models/project.dart';

/// Data-access layer for projects and their photos.
///
/// All persistence logic lives here so the rest of the app (providers, UI) only
/// ever deals with [Project] / [Photo] models, never raw SQL.
class ProjectRepository {
  ProjectRepository({DatabaseHelper? dbHelper})
      : _dbHelper = dbHelper ?? DatabaseHelper.instance;

  final DatabaseHelper _dbHelper;

  // --- Projects ---

  /// Returns all projects (newest first), each hydrated with its photos
  /// ordered oldest-first so [Project.baselinePhoto] is the first shot taken.
  Future<List<Project>> getProjects() async {
    final db = await _dbHelper.database;

    final projectRows = await db.query(
      AppConstants.tableProjects,
      orderBy: '${Project.colCreatedAt} DESC',
    );

    final projects = <Project>[];
    for (final row in projectRows) {
      final id = row[Project.colId] as int;
      final photos = await _getPhotosForProject(db, id);
      projects.add(Project.fromMap(row, photos: photos));
    }
    return projects;
  }

  /// Inserts a new project and returns it with its generated id.
  Future<Project> createProject(String name) async {
    final db = await _dbHelper.database;
    final project = Project(name: name, createdAt: DateTime.now());
    final id = await db.insert(
      AppConstants.tableProjects,
      project.toMap(),
    );
    return project.copyWith(id: id);
  }

  /// Renames an existing project.
  Future<void> renameProject(int projectId, String newName) async {
    final db = await _dbHelper.database;
    await db.update(
      AppConstants.tableProjects,
      {Project.colName: newName},
      where: '${Project.colId} = ?',
      whereArgs: [projectId],
    );
  }

  /// Deletes a project. Photos are removed via ON DELETE CASCADE.
  Future<void> deleteProject(int projectId) async {
    final db = await _dbHelper.database;
    await db.delete(
      AppConstants.tableProjects,
      where: '${Project.colId} = ?',
      whereArgs: [projectId],
    );
  }

  Future<int> countProjects() async {
    final db = await _dbHelper.database;
    final result = await db
        .rawQuery('SELECT COUNT(*) AS c FROM ${AppConstants.tableProjects}');
    return Sqflite.firstIntValue(result) ?? 0;
  }

  // --- Photos ---

  /// Appends a photo (already saved to disk) to a project.
  Future<Photo> addPhoto(int projectId, String filePath) async {
    final db = await _dbHelper.database;
    final photo = Photo(
      projectId: projectId,
      filePath: filePath,
      createdAt: DateTime.now(),
    );
    final id = await db.insert(AppConstants.tablePhotos, photo.toMap());
    return photo.copyWith(id: id);
  }

  Future<void> deletePhoto(int photoId) async {
    final db = await _dbHelper.database;
    await db.delete(
      AppConstants.tablePhotos,
      where: '${Photo.colId} = ?',
      whereArgs: [photoId],
    );
  }

  Future<List<Photo>> _getPhotosForProject(Database db, int projectId) async {
    final rows = await db.query(
      AppConstants.tablePhotos,
      where: '${Photo.colProjectId} = ?',
      whereArgs: [projectId],
      orderBy: '${Photo.colCreatedAt} ASC',
    );
    return rows.map(Photo.fromMap).toList();
  }
}
