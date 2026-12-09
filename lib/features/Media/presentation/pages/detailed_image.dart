// Required Notice: Copyright 2026 Moussa Jammoul (https://github.com/moussa-jammoul/campus-local-frontend)
// Licensed under the PolyForm Noncommercial License 1.0.0.
// See LICENSE.md in the project root or https://polyformproject.org/licenses/noncommercial/1.0.0 for full terms.
import 'dart:typed_data';


import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutterfrontenduniprojectmanager/core/database/local/providersAndForms/media/form.dart';
import 'package:flutterfrontenduniprojectmanager/core/database/local/providersAndForms/media/media_provider.dart';
import 'package:flutterfrontenduniprojectmanager/core/ui/errorpage/error_page.dart';
import 'package:flutterfrontenduniprojectmanager/core/ui/loadingpage/loadingpage.dart';
import 'package:flutterfrontenduniprojectmanager/features/Media/presentation/widgets/media_detail_sheet.dart';
import 'package:flutterfrontenduniprojectmanager/features/Media/service/ImageService/media_image_service.dart';
import 'package:go_router/go_router.dart';
import 'package:collection/collection.dart';


const double ktoolbarheightAppbar = 40;

class DetailedImage extends ConsumerStatefulWidget {
  const DetailedImage({super.key, required this.imageUuid});
  final String imageUuid;

  @override
  ConsumerState<DetailedImage> createState() => _DetailedImageState();
}

class _DetailedImageState extends ConsumerState<DetailedImage> {
  late final MediaImageService _service;
  Uint8List? _binary;
  bool _bytesLoaded = false;
  int? _loadedId;

  @override
  void initState() {
    super.initState();
    _service = ref.read(mediaImageServiceProvider.notifier);
    _loadBytes();
  }

  Future<void> _loadBytes() async {
    final media = ref
        .read(mediaProvider)
        ?.firstWhereOrNull((m) => m.uuid == widget.imageUuid);
    final id = media?.id;
    if (id == null) return;

    _loadedId = id;
    final result = await _service.returnMediaImage(id);
    if (!mounted) return;
    setState(() {
      _binary = result;
      _bytesLoaded = true;
    });
  }

  @override
  void dispose() {
   
    final id = _loadedId;
    if (id != null) _service.markInvisibleImage(id);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    // watching the list gives us the live media, so edits show immediately
    final media = ref
        .watch(mediaProvider)
        ?.firstWhereOrNull((m) => m.uuid == widget.imageUuid);

    if (media == null) {
      return const AppErrorPage(
        title: 'Image not found',
        message: 'It may have been deleted or is no longer loaded.',
      );
    }
    if (!_bytesLoaded) return const AppLoadingPage(message: 'Loading image...');

    final bool mediaExistLocally = media.mediaExistLocally ?? true;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        toolbarHeight: ktoolbarheightAppbar,
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        automaticallyImplyLeading: true,
        actions: [
          IconButton(
            onPressed: () =>
                MediaDetailSheet.show(context: context, media: media),
            icon: const Icon(Icons.menu),
          ),
        ],
      ),
      body: Center(
        child: _binary == null || !mediaExistLocally
            ? _brokenImage(scheme)
            : InteractiveViewer(
                minScale: 1,
                maxScale: 5,
                child: Image.memory(
                  _binary!,
                  fit: BoxFit.contain,
                  width: double.infinity,
                  height: double.infinity,
                  errorBuilder: (context, error, stackTrace) =>
                      _brokenImage(scheme),
                ),
              ),
      ),
    );
  }

  Widget _brokenImage(ColorScheme scheme) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.broken_image_outlined, size: 64, color: scheme.outline),
        const SizedBox(height: 12),
        Padding(
          padding: const EdgeInsets.all(10),
          child: Text(
            'Image could not be loaded or it does not exist in the current device, please make sure to run "Fetch Unavailable Media" inside the setting to get any missing media',
            style: TextStyle(color: scheme.onSurfaceVariant),
            textAlign: TextAlign.center,
          ),
        ),
      ],
    );
  }
}