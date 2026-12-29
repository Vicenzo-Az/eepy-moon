import 'dart:convert';
import 'dart:typed_data';

import 'package:file_selector/file_selector.dart' hide XFile;
import 'package:share_plus/share_plus.dart';

import '../../domain/backup/backup_file_gateway.dart';

/// Compartilhar (share_plus) e seletor de arquivos (file_selector) do sistema.
class PlatformBackupGateway implements BackupFileGateway {
  const PlatformBackupGateway();

  @override
  Future<bool> share({required String fileName, required String content}) async {
    final result = await SharePlus.instance.share(
      ShareParams(
        files: [
          XFile.fromData(
            Uint8List.fromList(utf8.encode(content)),
            mimeType: 'application/json',
          ),
        ],
        fileNameOverrides: [fileName],
        subject: 'Backup do Eepy Moon',
      ),
    );
    return result.status != ShareResultStatus.dismissed;
  }

  @override
  Future<String?> pick() async {
    // Sem filtro de tipo: o Android costuma entregar .json como "arquivo
    // genérico" (vindo do Drive ou do WhatsApp). O conteúdo é validado depois.
    final file = await openFile();
    return file?.readAsString();
  }
}
