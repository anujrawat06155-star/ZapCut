import 'dart:io';
import 'package:path_provider/path_provider.dart';

class ZapCutPipelineResult {
  final bool success;
  final File? outputFile;
  final String? errorMessage;

  const ZapCutPipelineResult({
    required this.success,
    this.outputFile,
    this.errorMessage,
  });
}

class ZapCutMediaPipeline {
  /// Step 1: Video + optional audio/tools ko safe tarike se local file mein render karein
  static Future<ZapCutPipelineResult> renderVideoSafely({
    required String inputVideoPath,
    String? audioFilePath,
    required Future<String?> Function(
      String inputPath,
      String outputPath,
      String? validAudioPath,
    ) runNativeOrFfmpegRender,
  }) async {
    try {
      final inputFile = File(inputVideoPath);
      if (!await inputFile.exists() || await inputFile.length() == 0) {
        return const ZapCutPipelineResult(
          success: false,
          errorMessage: 'Input video file nahi mili ya empty hai.',
        );
      }

      // Agar gaana/audio file missing ya corrupt ho to null kar dein taaki crash na ho
      String? validAudioPath;
      if (audioFilePath != null && audioFilePath.trim().isNotEmpty) {
        final audioFile = File(audioFilePath);
        if (await audioFile.exists() && await audioFile.length() > 0) {
          validAudioPath = audioFile.path;
        }
      }

      final tempDir = await getTemporaryDirectory();
      final outPath =
          '${tempDir.path}/zapcut_out_${DateTime.now().millisecondsSinceEpoch}.mp4';

      final renderedPath = await runNativeOrFfmpegRender(
        inputFile.path,
        outPath,
        validAudioPath,
      );

      final finalPath = (renderedPath != null && renderedPath.trim().isNotEmpty)
          ? renderedPath
          : outPath;

      final outFile = File(finalPath);
      if (!await outFile.exists() || await outFile.length() == 0) {
        return const ZapCutPipelineResult(
          success: false,
          errorMessage: 'Conversion failed: Output video file empty ya missing hai.',
        );
      }

      return ZapCutPipelineResult(
        success: true,
        outputFile: outFile,
      );
    } catch (e) {
      return ZapCutPipelineResult(
        success: false,
        errorMessage: 'Conversion failed: ${e.toString()}',
      );
    }
  }

  /// Step 2: Pehle local file safely save/render karein, uske baad upload chalayein
  static Future<void> saveAndUploadVideo({
    required String inputVideoPath,
    String? audioFilePath,
    required Future<String?> Function(
      String inputPath,
      String outputPath,
      String? validAudioPath,
    ) renderTask,
    required Future<void> Function(File readyFile) uploadTask,
    required void Function(String message) onStatus,
  }) async {
    onStatus('Video process ho raha hai...');

    final rendered = await renderVideoSafely(
      inputVideoPath: inputVideoPath,
      audioFilePath: audioFilePath,
      runNativeOrFfmpegRender: renderTask,
    );

    if (!rendered.success || rendered.outputFile == null) {
      onStatus(rendered.errorMessage ?? 'Conversion failed!');
      return;
    }

    try {
      onStatus('Video upload ho raha hai...');
      await uploadTask(rendered.outputFile!);
      onStatus('Video successfully upload ho gaya!');
    } catch (e) {
      onStatus('Upload error: ${e.toString()}');
    }
  }
}
