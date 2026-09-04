import 'dart:convert';
import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

import '../../core/styles/app_colors.dart';
import '../../core/styles/app_text_styles.dart';
import '../../core/widgets/loading_indicator.dart';
import '../auth/login/login_screen.dart';
import '../favorites/favorites_screen.dart';
import '../home/models/product_model.dart';
import '../home/widgets/product_card.dart';
import '../product_details/product_details_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _isUploadingPhoto = false;



  Future<void> _pickAndUploadPhoto() async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) return;

    try {
      final picker = ImagePicker();

      final XFile? pickedImage = await picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
        maxWidth: 800,
      );

      if (pickedImage == null) return;

      setState(() {
        _isUploadingPhoto = true;
      });


      final Uint8List imageBytes =
          await pickedImage.readAsBytes();


      const cloudName = 'gji7edym';
      const uploadPreset = 'forsa_tania_preset';

      final url = Uri.parse(
        'https://api.cloudinary.com/v1_1/$cloudName/image/upload',
      );

      final request = http.MultipartRequest(
        'POST',
        url,
      )
        ..fields['upload_preset'] = uploadPreset
        ..files.add(
          http.MultipartFile.fromBytes(
            'file',
            imageBytes,
            filename: pickedImage.name,
          ),
        );

      final response = await request.send();

      if (response.statusCode != 200 &&
          response.statusCode != 201) {
        final error =
            await response.stream.bytesToString();

        throw Exception(
          'Cloudinary upload failed: $error',
        );
      }

      final responseData =
          await response.stream.bytesToString();

      final json = jsonDecode(responseData);

      final photoUrl =
          json['secure_url'] as String;

      

      await user.updatePhotoURL(photoUrl);

      

      await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .update({
        'photoUrl': photoUrl,
      });

      

      await user.reload();

      if (!mounted) return;

      setState(() {
        _isUploadingPhoto = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Profile picture updated successfully',
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isUploadingPhoto = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Failed to upload image: $e',
          ),
        ),
      );
    }
  }

  
  
  

  Future<void> _logout(BuildContext context) async {
    await FirebaseAuth.instance.signOut();

    if (context.mounted) {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(
          builder: (_) => const LoginScreen(),
        ),
        (route) => false,
      );
    }
  }

  
  
  

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final uid = user?.uid;

    final isDark =
        Theme.of(context).brightness == Brightness.dark;

    final backgroundColor =
        isDark ? Colors.black : Colors.white;

    final textColor =
        isDark ? Colors.white : const Color(0xFF6B3F3F);

    final secondaryTextColor =
        isDark ? Colors.white70 : const Color(0xFF6B3F3F);

    return Scaffold(
      backgroundColor: backgroundColor,

      
      
      

      appBar: AppBar(
        backgroundColor: AppColors.bubbleMine,
        elevation: 0,
        title: const Text(
          'My account',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      
      
      

      body: uid == null
          ? Center(
              child: Text(
                'Log in to view your account',
                style: TextStyle(
                  color: textColor,
                ),
              ),
            )
          : ListView(
              padding: const EdgeInsets.only(
                bottom: 32,
              ),
              children: [

                
                
                

                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Row(
                    children: [

                      
                      
                      

                      GestureDetector(
                        onTap: _isUploadingPhoto
                            ? null
                            : _pickAndUploadPhoto,
                        child: Stack(
                          alignment: Alignment.bottomRight,
                          children: [

                            CircleAvatar(
                              radius: 32,

                              backgroundColor: isDark
                                  ? const Color(0xFF242424)
                                  : AppColors.inputFill,

                              backgroundImage:
                                  user?.photoURL != null
                                      ? NetworkImage(
                                          user!.photoURL!,
                                        )
                                      : null,

                              child: _isUploadingPhoto
                                  ? const SizedBox(
                                      width: 28,
                                      height: 28,
                                      child:
                                          CircularProgressIndicator(
                                        strokeWidth: 3,
                                      ),
                                    )
                                  : user?.photoURL == null
                                      ? Icon(
                                          Icons.person,
                                          size: 32,
                                          color: isDark
                                              ? Colors.white70
                                              : AppColors
                                                  .textSecondary,
                                        )
                                      : null,
                            ),

                            
                            
                            

                            Container(
                              width: 25,
                              height: 25,
                              decoration: BoxDecoration(
                                color: AppColors.primary,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: backgroundColor,
                                  width: 2,
                                ),
                              ),
                              child: const Icon(
                                Icons.camera_alt,
                                size: 13,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(width: 16),

                      
                      
                      

                      Expanded(
                        child: Text(
                          user?.displayName ??
                              user?.email ??
                              '',
                          style: AppTextStyles.title.copyWith(
                            color: textColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                
                
                

                ListTile(
                  leading: const Icon(
                    Icons.favorite_border,
                    color: AppColors.primary,
                  ),
                  title: Text(
                    'Favorites',
                    style: TextStyle(
                      color: textColor,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  trailing: Icon(
                    Icons.chevron_right,
                    color: textColor,
                  ),
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) =>
                            const FavoritesScreen(),
                      ),
                    );
                  },
                ),

                Divider(
                  height: 32,
                  color: isDark
                      ? Colors.white24
                      : Colors.black12,
                ),

                
                
                

                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                  ),
                  child: Text(
                    'My products',
                    style: AppTextStyles.title.copyWith(
                      color: textColor,
                    ),
                  ),
                ),

                const SizedBox(height: 8),

                StreamBuilder<QuerySnapshot>(
                  stream: FirebaseFirestore.instance
                      .collection('products')
                      .where(
                        'sellerId',
                        isEqualTo: uid,
                      )
                      .snapshots(),

                  builder: (context, snapshot) {

                    if (snapshot.hasError) {
                      return Padding(
                        padding:
                            const EdgeInsets.symmetric(
                          vertical: 40,
                        ),
                        child: Center(
                          child: Text(
                            'An error occurred while loading your products',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: secondaryTextColor,
                            ),
                          ),
                        ),
                      );
                    }

                    if (!snapshot.hasData) {
                      return const Padding(
                        padding:
                            EdgeInsets.symmetric(
                          vertical: 40,
                        ),
                        child: LoadingIndicator(),
                      );
                    }

                    final docs =
                        snapshot.data!.docs;

                    if (docs.isEmpty) {
                      return Padding(
                        padding:
                            const EdgeInsets.symmetric(
                          vertical: 40,
                        ),
                        child: Center(
                          child: Text(
                            'You have not listed any products yet',
                            style: TextStyle(
                              color:
                                  secondaryTextColor,
                            ),
                          ),
                        ),
                      );
                    }

                    final products = docs
                        .map(
                          (d) => ProductModel.fromMap(
                            d.data()
                                as Map<String, dynamic>,
                            d.id,
                          ),
                        )
                        .toList();

                    products.sort(
                      (a, b) => b.createdAt
                          .compareTo(a.createdAt),
                    );

                    return GridView.builder(
                      shrinkWrap: true,
                      physics:
                          const NeverScrollableScrollPhysics(),
                      padding:
                          const EdgeInsets.all(12),
                      itemCount: products.length,

                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        childAspectRatio: 0.7,
                      ),

                      itemBuilder:
                          (context, index) {
                        final product =
                            products[index];

                        return ProductCard(
                          product: product,
                          onTap: () {
                            Navigator.of(context)
                                .push(
                              MaterialPageRoute(
                                builder: (_) =>
                                    ProductDetailsScreen(
                                  product: product,
                                ),
                              ),
                            );
                          },
                        );
                      },
                    );
                  },
                ),

                Divider(
                  height: 32,
                  color: isDark
                      ? Colors.white24
                      : Colors.black12,
                ),

                
                
                

                ListTile(
                  leading: const Icon(
                    Icons.logout,
                    color: Colors.red,
                  ),
                  title: const Text(
                    'Log out',
                    style: TextStyle(
                      color: Colors.red,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  onTap: () => _logout(context),
                ),
              ],
            ),
    );
  }
}