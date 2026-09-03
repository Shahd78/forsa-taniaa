import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_application_1/core/styles/app_colors.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/widgets/custom_button.dart';
import '../auth/widgets/custom_text_form_field.dart';
import '../home/models/product_model.dart';
import 'cubit/product_creation_cubit.dart';
import 'cubit/product_creation_state.dart';

class ProductFormScreen extends StatefulWidget {
  final List<File> images;

  const ProductFormScreen({
    super.key,
    required this.images,
  });

  @override
  State<ProductFormScreen> createState() => _ProductFormScreenState();
}

class _ProductFormScreenState extends State<ProductFormScreen> {
  final _formKey = GlobalKey<FormState>();

  final _titleController = TextEditingController();
  final _categoryController = TextEditingController();
  final _priceController = TextEditingController();
  final _descriptionController = TextEditingController();

  bool _negotiable = false;
  ProductCondition _condition = ProductCondition.used;

  @override
  void dispose() {
    _titleController.dispose();
    _categoryController.dispose();
    _priceController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _publish(BuildContext blocContext) {
    if (_formKey.currentState!.validate()) {
      blocContext.read<ProductCreationCubit>().publishProduct(
            images: widget.images,
            title: _titleController.text.trim(),
            category: _categoryController.text.trim(),
            price: double.tryParse(_priceController.text) ?? 0,
            negotiable: _negotiable,
            description: _descriptionController.text.trim(),
            condition: _condition,
          );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark =
        Theme.of(context).brightness == Brightness.dark;

    final backgroundColor =
        isDark ? Colors.black : Colors.white;

    return BlocProvider(
      create: (_) => ProductCreationCubit(),
      child: Scaffold(
        backgroundColor: backgroundColor,

        
        appBar: AppBar(
          backgroundColor: AppColors.bubbleMine,
          elevation: 0,
          title: const Text(
            'Product details',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),

        body: Builder(
          builder: (blocContext) {
            return BlocConsumer<ProductCreationCubit,
                ProductCreationState>(
              listener: (context, state) {
                if (state.status ==
                    ProductCreationStatus.success) {
                  Navigator.of(context)
                      .popUntil((route) => route.isFirst);
                }

                if (state.status ==
                        ProductCreationStatus.error &&
                    state.errorMessage != null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(state.errorMessage!),
                    ),
                  );
                }
              },

              builder: (context, state) {
                final isUploading =
                    state.status ==
                        ProductCreationStatus.uploading;

                return SingleChildScrollView(
                  padding: const EdgeInsets.all(20),

                  child: Form(
                    key: _formKey,

                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,

                      children: [

                        
                        SizedBox(
                          height: 100,
                          child: ListView.separated(
                            scrollDirection:
                                Axis.horizontal,
                            itemCount:
                                widget.images.length,

                            separatorBuilder: (_, _) =>
                                const SizedBox(width: 8),

                            itemBuilder:
                                (context, index) {
                              return ClipRRect(
                                borderRadius:
                                    BorderRadius.circular(10),

                                child: Image.file(
                                  widget.images[index],
                                  width: 100,
                                  fit: BoxFit.cover,
                                ),
                              );
                            },
                          ),
                        ),

                        const SizedBox(height: 16),

                        
                        CustomTextFormField(
                          label: 'Product title',
                          hint: 'Product title',
                          controller: _titleController,
                          validator: (v) {
                            if (v == null || v.isEmpty) {
                              return 'Required';
                            }
                            return null;
                          },
                        ),

                        
                        CustomTextFormField(
                          label: 'Product type',
                          hint: 'Product type',
                          controller: _categoryController,
                          validator: (v) {
                            if (v == null || v.isEmpty) {
                              return 'Required';
                            }
                            return null;
                          },
                        ),

                        
                        CustomTextFormField(
                          label: 'Price',
                          hint: 'Price',
                          controller: _priceController,
                          keyboardType:
                              TextInputType.number,
                          validator: (v) {
                            if (v == null ||
                                double.tryParse(v) == null) {
                              return 'Invalid price';
                            }
                            return null;
                          },
                        ),

                        
                        NegotiableToggle(
                          value: _negotiable,
                          onChanged: (v) {
                            setState(() {
                              _negotiable = v;
                            });
                          },
                        ),

                        const SizedBox(height: 12),

                        
                        CustomTextFormField(
                          label: 'Product description',
                          hint: 'Product description',
                          controller:
                              _descriptionController,
                          validator: (v) {
                            if (v == null || v.isEmpty) {
                              return 'Required';
                            }
                            return null;
                          },
                        ),

                        
                        ConditionSelector(
                          value: _condition,
                          onChanged: (v) {
                            setState(() {
                              _condition = v;
                            });
                          },
                        ),

                        const SizedBox(height: 24),

                        
                        CustomButton(
                          label: 'Publish product',
                          isLoading: isUploading,
                          onPressed: () =>
                              _publish(blocContext),
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}






class NegotiableToggle extends StatelessWidget {
  final bool value;
  final ValueChanged<bool> onChanged;

  const NegotiableToggle({
    super.key,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final isDark =
        Theme.of(context).brightness == Brightness.dark;

    final textColor =
        isDark ? Colors.white : const Color(0xFF6B3F3F);

    return Row(
      mainAxisAlignment:
          MainAxisAlignment.spaceBetween,

      children: [
        Text(
          'Negotiable',
          style: TextStyle(
            color: textColor,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),

        Switch(
          value: value,
          onChanged: onChanged,
          activeThumbColor: AppColors.primary,
        ),
      ],
    );
  }
}






class ConditionSelector extends StatelessWidget {
  final ProductCondition value;
  final ValueChanged<ProductCondition> onChanged;

  const ConditionSelector({
    super.key,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final isDark =
        Theme.of(context).brightness == Brightness.dark;

    final textColor =
        isDark ? Colors.white : const Color(0xFF6B3F3F);

    return Column(
      crossAxisAlignment:
          CrossAxisAlignment.start,

      children: [
        Text(
          'Condition',
          style: TextStyle(
            color: textColor,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),

        const SizedBox(height: 4),

        Row(
          children: [
            _option(
              context,
              'New',
              ProductCondition.newItem,
            ),

            const SizedBox(width: 16),

            _option(
              context,
              'Used',
              ProductCondition.used,
            ),
          ],
        ),
      ],
    );
  }

  Widget _option(
    BuildContext context,
    String label,
    ProductCondition condition,
  ) {
    final isDark =
        Theme.of(context).brightness == Brightness.dark;

    final textColor =
        isDark ? Colors.white : const Color(0xFF6B3F3F);

    return Row(
      mainAxisSize: MainAxisSize.min,

      children: [
        Radio<ProductCondition>(
          value: condition,
          groupValue: value,
          activeColor: AppColors.primary,
          onChanged: (v) {
            if (v != null) {
              onChanged(v);
            }
          },
        ),

        Text(
          label,
          style: TextStyle(
            color: textColor,
            fontSize: 15,
          ),
        ),
      ],
    );
  }
}