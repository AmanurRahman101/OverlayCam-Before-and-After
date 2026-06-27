import 'package:flutter/foundation.dart';

import '../core/constants/app_constants.dart';
import '../data/models/photo.dart';
import '../data/models/project.dart';
import '../data/repositories/project_repository.dart';

/// Simple loading/ready/error states for the project list.
enum ProjectsStatus { initial, loading, ready, error }

/// Owns the in-memory project list and mediates between the UI and the
/// [ProjectRepository]. Exposed to the widget tree via Provider.
class ProjectProvider extends ChangeNotifier {
  ProjectProvider({ProjectRepository? repository})
      : _repository = repository ?? ProjectRepository();

  final ProjectRepository _repository;

  ProjectsStatus _status = ProjectsStatus.initial;
  ProjectsStatus get status => _status;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  List<Project> _projects = [];
  List<Project> get projects => List.unmodifiable(_projects);

  int get projectCount => _projects.length;

  /// Whether a free user can create another project. Pro users are unlimited.
  bool canCreateProject({required bool isPro}) {
    if (isPro) return true;
    return _projects.length < AppConstants.freeProjectLimit;
  }

  /// Loads all projects from storage. Safe to call multiple times.
  Future<void> loadProjects() async {
    _status = ProjectsStatus.loading;
    notifyListeners();
    try {
      _projects = await _repository.getProjects();
      _status = ProjectsStatus.ready;
    } catch (e) {
      _errorMessage = e.toString();
      _status = ProjectsStatus.error;
    }
    notifyListeners();
  }

  /// Creates a project and prepends it to the list. The caller is responsible
  /// for enforcing the paywall via [canCreateProject] beforehand.
  Future<Project> createProject(String name) async {
    final project = await _repository.createProject(name.trim());
    _projects = [project, ..._projects];
    notifyListeners();
    return project;
  }

  Future<void> renameProject(int projectId, String newName) async {
    await _repository.renameProject(projectId, newName.trim());
    _projects = [
      for (final p in _projects)
        if (p.id == projectId) p.copyWith(name: newName.trim()) else p,
    ];
    notifyListeners();
  }

  Future<void> deleteProject(int projectId) async {
    await _repository.deleteProject(projectId);
    _projects = _projects.where((p) => p.id != projectId).toList();
    notifyListeners();
  }

  /// Appends a captured photo to a project and refreshes that project's list.
  Future<void> addPhoto(int projectId, String filePath) async {
    final photo = await _repository.addPhoto(projectId, filePath);
    _projects = [
      for (final p in _projects)
        if (p.id == projectId)
          p.copyWith(photos: [...p.photos, photo])
        else
          p,
    ];
    notifyListeners();
  }

  /// Convenience lookup used by detail/camera screens.
  Project? projectById(int projectId) {
    for (final p in _projects) {
      if (p.id == projectId) return p;
    }
    return null;
  }

  /// The baseline (first) photo for a project, used for the ghost overlay.
  Photo? baselinePhotoFor(int projectId) =>
      projectById(projectId)?.baselinePhoto;
}
