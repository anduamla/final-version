

import 'dart:io';

void main() async {
  final libDir = Directory('lib');
  if (!libDir.existsSync()) {
    print('lib directory not found');
    return;
  }

  // Define how we map paths
  final Map<String, String> pathMapping = {};

  // 1. Gather all dart files
  final allFiles = libDir
      .listSync(recursive: true)
      .whereType<File>()
      .where((file) => file.path.endsWith('.dart'))
      .toList();

  for (final file in allFiles) {
    final originalPath = file.path.replaceAll('\\', '/');
    String newPath = originalPath;

    // Handle core structure
    if (originalPath.startsWith('lib/core/')) {
      final parts = originalPath.split('/'); // lib, core, type, filename
      if (parts.length >= 4) {
        final type = parts[2]; // constants, theme, network, widgets, utils
        final rest = parts.sublist(3).join('/');
        newPath = 'lib/$type/$rest';
      }
    } 
    // Handle features structure
    else if (originalPath.startsWith('lib/features/')) {
      final parts = originalPath.split('/'); // lib, features, featureName, layerName, ..., filename
      if (parts.length >= 5) {
        final featureName = parts[2];
        final layerName = parts[3]; // models, screens, widgets, providers, etc
        
        if (layerName == 'models') {
          String filename = parts.last;
          if (!filename.endsWith('_model.dart')) {
             filename = filename.replaceAll('.dart', '_model.dart');
          }
          newPath = 'lib/models/$filename';
        } else if (layerName == 'screens') {
          final rest = parts.sublist(4).join('/');
          newPath = 'lib/screens/$featureName/$rest';
        } else if (layerName == 'widgets' || layerName == 'providers' || layerName == 'services') {
          final rest = parts.sublist(4).join('/');
          newPath = 'lib/$layerName/$rest';
        } else {
          newPath = 'lib/$layerName/$featureName/${parts.last}';
        }
      }
    }

    if (originalPath != newPath) {
      pathMapping[originalPath] = newPath;
    }
  }

  print('Found ${pathMapping.length} files to move.');

  // Create a mapping of package import strings
  // package:mobile_app/features/auth/models/user.dart -> package:mobile_app/models/user_model.dart
  final Map<String, String> importMapping = {};
  pathMapping.forEach((oldPath, newPath) {
    final oldImport = 'package:mobile_app/' + oldPath.substring(4); // Remove 'lib/'
    final newImport = 'package:mobile_app/' + newPath.substring(4);
    importMapping[oldImport] = newImport;
  });

  // 2. Update imports in all files BEFORE moving them
  for (final file in allFiles) {
    String content = await file.readAsString();
    bool changed = false;

    importMapping.forEach((oldImport, newImport) {
      if (content.contains(oldImport)) {
        content = content.replaceAll(oldImport, newImport);
        changed = true;
      }
    });

    if (changed) {
      await file.writeAsString(content);
      print('Updated imports in $file');
    }
  }

  // 3. Move the files
  for (final oldPath in pathMapping.keys) {
    final newPath = pathMapping[oldPath]!;
    final file = File(oldPath);
    
    final newFile = File(newPath);
    await newFile.parent.create(recursive: true);
    
    await file.rename(newPath);
    print('Moved $oldPath -> $newPath');
  }

  print('Done refactoring!');
}
