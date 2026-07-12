import 'package:flutter/material.dart';
import 'package:gallery_saver_plus/gallery_saver.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/widgets/app_widgets.dart';

class FullScreenImagePage extends StatefulWidget {
  final String imageUrl;

  const FullScreenImagePage({required this.imageUrl});

  @override
  State<FullScreenImagePage> createState() => _FullScreenImagePageState();
}

class _FullScreenImagePageState extends State<FullScreenImagePage> {
  bool _isSaving = false;

  void _saveNetworkImage(BuildContext context, String imagePath) async {
    setState(() {
      _isSaving = true;
    });
    try {
      bool? success = await GallerySaver.saveImage(imagePath);
      if (success == true) {
        if (mounted) {
          showAppSnackBar(
            context,
            message: 'تم حفظ الصورة في المعرض بنجاح',
            isSuccess: true,
          );
        }
      } else {
        if (mounted) {
          showAppSnackBar(
            context,
            message: 'فشل حفظ الصورة في المعرض',
          );
        }
      }
    } catch (e) {
      if (mounted) {
        showAppSnackBar(
          context,
          message: 'حدث خطأ أثناء حفظ الصورة',
        );
      }
      debugPrint('Error saving image: ${e.toString()}');
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.white, size: 28),
          onPressed: () => Navigator.of(context).pop(),
        ),
        actions: [
          IconButton(
            onPressed: _isSaving
                ? null
                : () => _saveNetworkImage(context, widget.imageUrl),
            icon: _isSaving
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2,
                    ),
                  )
                : const Icon(
                    Icons.download_rounded,
                    size: 28,
                    color: Colors.white,
                  ),
          ),
          const SizedBox(width: AppSizes.sm),
        ],
      ),
      body: Center(
        child: InteractiveViewer(
          minScale: 0.5,
          maxScale: 4.0,
          child: Container(
            width: double.infinity,
            height: double.infinity,
            child: Image.network(
              widget.imageUrl,
              fit: BoxFit.contain,
              alignment: Alignment.center,
              loadingBuilder: (context, child, loadingProgress) {
                if (loadingProgress == null) return child;
                return const Center(
                  child: CircularProgressIndicator(color: Colors.white),
                );
              },
              errorBuilder: (context, error, stackTrace) {
                return const Center(
                  child: Icon(
                    Icons.broken_image_rounded,
                    color: Colors.white54,
                    size: 64,
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
