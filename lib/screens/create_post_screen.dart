// lib/screens/create_post_screen.dart
import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import '../utils/colors.dart';
import '../providers/post_provider.dart';
import '../providers/thread_provider.dart';
import '../services/auth_service.dart';


class CreatePostScreen extends StatefulWidget {
// ito yung nagde-declare ng CreatePostScreen bilang StatefulWidget - ibig sabihin may state ito na nagbabago
  const CreatePostScreen({super.key});
// ito yung constructor ng widget - tumatanggap ng optional key parameter, ginagamit ng Flutter para i-identify ang widgets

  @override
  State<CreatePostScreen> createState() => _CreatePostScreenState();
// ito ang function na nag ccreate ng state object kung saan nakalagay yung lahat ng variables at logic
}

class _CreatePostScreenState extends State<CreatePostScreen> {
// ito ang state class - dito nakalagay ang lahat ng data at functions na nagbabago sa screen
  final _formKey = GlobalKey<FormState>();
  // final - once na naassined na siya hindi na siya maiiba or mababago
// ito naman is gumagawa ng GlobalKey para ma-identify yung Form widget - magagamit ito para sa form validation kung kailangan
  final _contentController = TextEditingController();
// ito naman is gumagawa ng TextEditingController para ma-control ang text input field - ito ang gagamitin para makuha ang text na tina-type ng user
  final ImagePicker _picker = ImagePicker();
// ito naman is gumagawa ng instance ng ImagePicker - ito ang object na gagamitin para mag-pick ng images
  List<XFile> _selectedImages = [];
// ito naman is nagde-declare ng list na mag-istore ng mga napiling images - XFile type para gumana sa web at mobile

  bool _isPosting = false;
// ito naman is boolean flag na nag-i-indicate kung nagpo-post pa yung user- ginagamit para i-disable ang post button habang naglo-loading pa

  @override
  void dispose() {
// ito naman is lifecycle method na tinatawag kapag nasira na ang widget - dito naglilinis ng resources
    _contentController.dispose();
// ito naman is dinidispose ang TextEditingController para mag-free ng memory at maiwasan ang memory leak
    super.dispose();
// siya yung nag ccall sa dispose method ng parent class para ma-clean up din ang ibang resources
  }

  Future<void> _pickImage() async {
// ito yung asynchronous function para pumili ng mga images - yung Future is nagsasabing hindi ito agad matatapos
    if (_selectedImages.length >= 10) {
// ito ay para sa kung ang napiling images ay 10 na which is yung maximum na pag upload ng images
      ScaffoldMessenger.of(context).showSnackBar(
// ito yung nagpapakita ng SnackBar (temporary message) sa baba ng screen
        const SnackBar(
// gumagawa ng SnackBar widget
          content: Text('Maximum 10 photos allowed'),
// ito naman yung message na ipapakita sa SnackBar
          backgroundColor: Colors.orange,
// ito yung color orange na background ng SnackBar
        ),
      );
      return;
// dito tumitigil para hindi na mag continue sa pag pick ng images.
    }

    try {
// try-catch block para ihandle ang errors kung may mangyari man
      final List<XFile> images = await _picker.pickMultiImage();
// tinatawag ang pickMultiImage() para pumili ng multiple images - nag-o-open ito ng gallery, naghihintay hanggang pumili ang user
      if (images.isNotEmpty) {
// kung may napiling images (hindi empty ang list)
        if (_selectedImages.length + images.length > 10) {
// kung ang total ng existing at bagong images ay lalagpas sa 10
          final int remaining = 10 - _selectedImages.length;
// kinocompute kung ilan pa ang pwedeng idagdag hanggang 10

          setState(() {
// setState - ito ang nagti-trigger ng rebuild ng UI para mag-reflect ang changes

            _selectedImages.addAll(images.take(remaining));
// idinadagdag lang ang first 'remaining' na images sa listahan para hindi lumagpas sa limit
          });
          ScaffoldMessenger.of(context).showSnackBar(
// nagpapakita ng message na ilan lang ang na-add

            SnackBar(
              content: Text('Only $remaining more photos were added. (Limit: 10)'),
              backgroundColor: Colors.orange,
            ),
          );
        } else {
// text or message kung hindi lalagpas sa 10

          setState(() {
// nagre-rebuild ng UI

            _selectedImages.addAll(images);
// idinadagdag lahat ng napiling images sa listahan
          });
        }
      }
    } catch (e) {
// kung may error na nangyari sa pag-pick ng images

      debugPrint('Error picking images: $e');
// nagpi-print ng error sa console para ma-debug
    }
  }

  void _removeImage(int index) {
// function para mag-alis ng image from list - tumatanggap ng index kung aling image ang tatanggalin

    setState(() {
// setState para mag-rebuild ang UI

      _selectedImages.removeAt(index);
// tinatanggal yung image sa specific index position
    });
  }

  Future<void> _handleCreateThread() async {
// ang main function para gumawa ng bagong thread/post - asynchronous ito
    if (_contentController.text.trim().isEmpty && _selectedImages.isEmpty) {
// kung walang laman ang text field (after removing spaces) at walang napiling images
      ScaffoldMessenger.of(context).showSnackBar(
// nagpapakita ng error message
        const SnackBar(
          content: Text('Please enter content or select an image'),
          backgroundColor: Colors.red,
        ),
      );
      return;
// dito siya mag sstop
    }

    setState(() => _isPosting = true);
// siniset sa true ang _isPosting at nire-rebuild ang UI - ito ay magdi-disable sa post button
    final authService = Provider.of<AuthService>(context, listen: false);
// kinukuha ang AuthService instance gamit ang provider - listen: false para hindi mag-rebuild ang widget kapag nagbago ang auth state
    final currentUser = authService.currentUser;
// kinukuha ang current user object mula sa authService
    final username = currentUser?['username'] ?? 'guest';
// kinukuha ang username mula sa user object - kung null o wala, 'guest' ang default value
    final displayName = currentUser?['fullName'] ?? username;
// kinukuha ang fullName - kung wala, username ang gagamitin

    String userAvatar;
// nagde-declare ng variable para sa user avatar (yung unang letter)

    if (displayName.isNotEmpty) {
// kung may laman ang displayName

      userAvatar = displayName[0].toUpperCase();
// kinukuha ang unang character ng displayName at ginagawang uppercase
    } else if (username.isNotEmpty) {
// kung walang displayName pero may username

      userAvatar = username[0].toUpperCase();
// kinukuha ang unang character ng username at ginagawang uppercase
    } else {
// kung wala talagang kahit ano

      userAvatar = 'U';
// default avatar ay 'U'
    }

    final threadProvider = Provider.of<ThreadProvider>(context, listen: false);
// kinukuha ang ThreadProvider instance para magamit ang createThread method
    // Convert XFile to path strings
    List<String>? imagePaths = _selectedImages.isNotEmpty
        ? _selectedImages.map((file) => file.path).toList()
        : null;
// kino-convert ang list ng XFile sa list ng strings (file paths) - kung walang images, null ang value
    threadProvider.createThread(
// tinatawag ang createThread method ng threadProvider para i-save ang post
      content: _contentController.text.trim(),
// ipinapasa ang text content na walang extra spaces sa simula at dulo
      username: username.startsWith('@') ? username : '@$username',
// ipinapasa ang username - kung hindi pa nagsisimula sa @, nilalagyan ng @
      userAvatar: userAvatar,
// ipinapasa ang avatar (unang letter)
      images: imagePaths,
// ipinapasa ang list ng image paths (pwede null)
    );

    await Future.delayed(const Duration(milliseconds: 500));
// naghihintay ng 500 milliseconds - ito ay para sure na na-save na ang thread bago mag-proceed

    if (mounted) {
// sinusuri kung ang widget ay naka-mount pa (hindi pa na-close ang screen)
      ScaffoldMessenger.of(context).showSnackBar(
// nagpapakita ng success message
        SnackBar(
          content: Row(
// ang content ng SnackBar ay Row na may icon at text
            children: [
              Icon(Icons.check_circle, color: AppColors.spotifyGreen),
// green check circle icon
              const SizedBox(width: 8),
// spacer na may 8 pixels width
              const Expanded(
// Expanded para mag-occupy ang text ng remaining space
                child: Text(
                  'Thread post created successfully!',
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ],
          ),
          backgroundColor: AppColors.card,
// background color ng SnackBar
          duration: const Duration(seconds: 2),
// magpapakita ng 2 seconds bago mawala
          behavior: SnackBarBehavior.floating,
// SnackBar na floating sa ibabaw ng UI
        ),
      );
      Navigator.pop(context);
// isinasara ang current screen at bumalik sa previous screen
    }
  }

  @override
  Widget build(BuildContext context) {
// build method - dito binu-build ang UI ng screen
    final authService = Provider.of<AuthService>(context);
// kinukuha ang AuthService para malaman kung naka-login ang user
    final isLoggedIn = authService.isLoggedIn;
// kinukuha ang boolean kung naka-login
    if (!isLoggedIn) {
// kung hindi naka-login ang user
      WidgetsBinding.instance.addPostFrameCallback((_) {
// nag-a-add ng callback na tatakbo pagkatapos ma-build ang frame
        Navigator.pop(context);
// isinasara ang create post screen
        ScaffoldMessenger.of(context).showSnackBar(
// nagpapakita ng error message
          const SnackBar(
            content: Text('Please log in to create posts'),
            backgroundColor: Colors.red,
          ),
        );
      });
    }

    return Scaffold(
// Scaffold ang main structure ng screen - nagbibigay ng app bar, body, atbp

      backgroundColor: AppColors.background,
// background color ng buong screen

      appBar: AppBar(
// ang app bar sa itaas ng screen
        backgroundColor: AppColors.card,
// kulay ng app bar
        elevation: 0,
// walang shadow sa app bar
        title: const Text(
// ang title na ipinapakita sa app bar
          'Create New Thread',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),

        leading: IconButton(
// ang button sa kaliwa ng app bar
          icon: const Icon(Icons.close, color: Colors.white),
// close icon na puti ang kulay
          onPressed: () => Navigator.pop(context),
// kapag pinindot, isasara ang screen
        ),
        actions: [
// ang mga actions sa kanan ng app bar
          TextButton(
// ang Post button
            onPressed: _isPosting ? null : _handleCreateThread,
// kung nagpo-post, disabled (null) - kung hindi, tatawagin ang _handleCreateThread
            child: Text(
              'Post',
              style: TextStyle(
                color: _isPosting ? Colors.grey : AppColors.spotifyGreen,
// kung nagpo-post, grey ang kulay - kung hindi, green
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
// ang main content ng screen - SingleChildScrollView para ma-scroll kapag maraming content
        physics: const BouncingScrollPhysics(),
// bouncing effect kapag nag-scroll sa iOS
        padding: const EdgeInsets.all(16),
// padding sa paligid ng content
        child: Form(
// Form widget para sa form-related features
          key: _formKey,
// key para ma-identify ang form
          child: Column(
// Column para vertical arrangement ng widgets
            crossAxisAlignment: CrossAxisAlignment.start,
// i-align sa kaliwa ang mga anak widgets
            children: [
// ang mga anak widgets ng Column
              Consumer<AuthService>(
// Consumer na nag-o-observe sa AuthService - automatic mag-rebuild kapag nagbago ang user data
                builder: (context, authService, child) {
// builder function na tinatawag kapag nagbago ang authService
                  final user = authService.currentUser;
// Ikinukuha ang current user
                  final username = user?['username'] ?? 'guest';
// kinukuha ang username, default 'guest'
                  final displayName = user?['fullName'] ?? username;
// kinukuha ang display name, default username

                  return Container(
// container na nagdi-display ng user info
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.card,
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: Row(
                      children: [
                        CircleAvatar(
// circular avatar
                          radius: 20,
                          backgroundColor: Colors.pink,
                          child: Text(
                            displayName.isNotEmpty ? displayName[0].toUpperCase() : 'U',
// ipinapakita ang unang letter ng display name
                            style: const TextStyle(color: Colors.white),
                          ),
                        ),
                        const SizedBox(width: 12),
// spacer na may 12 pixels width
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              displayName,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
// ipinapakita ang display name na may bold

                            const SizedBox(height: 4),

                            Text(
                              '@$username',
                              style: TextStyle(
                                color: Colors.grey[400],
                                fontSize: 12,
                              ),
                            ),
// ipinapakita ang username na may @
                          ],
                        ),
                      ],
                    ),
                  );
                },
              ),

              const SizedBox(height: 24),
// spacer na may 24 pixels height

              Text(
// label para sa text input

                'What\'s on your mind?',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),

              Stack(
// Stack para mag-overlap ang icon sa loob ng text field

                children: [
                  TextFormField(
// text input field

                    controller: _contentController,
// naka-connect sa controller para makuha ang text

                    style: const TextStyle(color: Colors.white),
                    maxLines: 8,
// maximum na 8 lines

                    maxLength: 500,
// maximum na 500 characters
                    decoration: InputDecoration(
                      hintText: 'Share your thoughts...',
                      hintStyle: const TextStyle(color: Colors.grey),
                      filled: true,
                      fillColor: AppColors.card,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(15),
                        borderSide: BorderSide.none,
                      ),
                      focusedBorder: OutlineInputBorder(
// border kapag naka-focus ang text field
                        borderRadius: BorderRadius.circular(15),
                        borderSide: BorderSide(color: AppColors.spotifyGreen, width: 2),
                      ),
                      contentPadding: const EdgeInsets.fromLTRB(40, 20, 20, 20),
// padding na may extra space sa kaliwa para sa icon

                      counterStyle: const TextStyle(color: Colors.grey),
                    ),
                  ),
                  Positioned(
// positioned widget para ilagay ang icon sa loob ng text field
                    left: 12,
                    top: 12,
                    child: Icon(Icons.edit, color: Colors.grey[600], size: 20),
// edit icon sa loob ng text field
                  ),
                ],
              ),

              const SizedBox(height: 20),

              // Image Selection Section - Full Width
              GestureDetector(
// GestureDetector para ma-detect ang tap para pumili ng images

                onTap: _pickImage,
// kapag pinindot, tatawagin ang _pickImage function

                child: Container(
                  width: double.infinity,
// buong width

                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                  decoration: BoxDecoration(
                    color: AppColors.card,
                    borderRadius: BorderRadius.circular(15),
                    border: Border.all(
                        color: _selectedImages.length >= 10 ? Colors.red.withOpacity(0.5) : Colors.grey[800]!,
// kung 10 na ang images, red border - kung hindi, grey border

                        width: 1.5
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                          Icons.image_outlined,
                          color: _selectedImages.length >= 10 ? Colors.red.withOpacity(0.5) : Colors.grey,
// kung 10 na, red icon - kung hindi, grey icon

                          size: 24
                      ),
                      const SizedBox(width: 12),
                      Text(
                        'Add photos (${_selectedImages.length}/10)',
// nagpapakita kung ilan ang napiling images

                        style: TextStyle(
                          color: _selectedImages.length >= 10 ? Colors.red.withOpacity(0.5) : Colors.grey,
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const Spacer(),
// nagpu-push ng mga widgets sa magkabilang dulo

                      if (_selectedImages.length >= 10)
// kung 10 na ang images

                        const Icon(Icons.error_outline, color: Colors.red, size: 20),
// nagpapakita ng error icon
                    ],
                  ),
                ),
              ),

              if (_selectedImages.isNotEmpty) ...[
// kung may napiling images, ipapakita ang preview section

                const SizedBox(height: 16),
                const Text(
                  'Selected Photos:',
                  style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 150,
// fixed height para sa horizontal scroll ng images
                  child: ListView.builder(
// ListView para i-display ang mga images
                    scrollDirection: Axis.horizontal,
// pahalang ang scroll
                    itemCount: _selectedImages.length,
// ilang items ang ididisplay
                    itemBuilder: (context, index) {
// builder function para sa bawat image
                      final file = _selectedImages[index];
// kinukuha ang image file sa specific index
                      return Stack(
// Stack para ma-overlay ang remove button sa image
                        children: [
                          Container(
                            margin: const EdgeInsets.only(right: 12),
                            width: 150,
                            height: 150,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(15),
                              border: Border.all(color: AppColors.spotifyGreen.withOpacity(0.5), width: 1),
                              color: Colors.black12,
                            ),
                            child: ClipRRect(
// nagca-cut ng image para maging rounded corners

                              borderRadius: BorderRadius.circular(15),
                              child: kIsWeb
// conditional - kung web
                                  ? Image.network(
// sa web, gamit ang Image.network
                                file.path,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) => const Center(
                                  child: Icon(Icons.broken_image, color: Colors.grey),
                                ),
// kung may error sa pag-load ng image, magpapakita ng broken image icon
                              )
                                  : Image.file(
// sa mobile, gamit ang Image.file

                                File(file.path),
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) => const Center(
                                  child: Icon(Icons.broken_image, color: Colors.grey),
                                ),
                              ),
                            ),
                          ),
                          Positioned(
// positioned widget para sa remove button

                            top: 8,
                            right: 20,
                            child: GestureDetector(
// GestureDetector para ma-detect ang tap sa remove button

                              onTap: () => _removeImage(index),
// kapag pinindot, tatawagin ang _removeImage function

                              child: Container(
                                padding: const EdgeInsets.all(4),
                                decoration: const BoxDecoration(
                                  color: Colors.black87,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(Icons.close, color: Colors.white, size: 18),
// X icon para sa remove
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ],

              const SizedBox(height: 30),
// spacer sa baba
            ],
          ),
        ),
      ),
    );
  }
}