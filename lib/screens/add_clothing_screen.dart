import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import '../models/clothing.dart';
import '../services/classifier_service.dart';
import '../services/clothing_service.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';

class AddClothingScreen extends StatefulWidget {
  const AddClothingScreen({super.key});

  @override
  State<AddClothingScreen> createState() => _AddClothingScreenState();
}

class _AddClothingScreenState extends State<AddClothingScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _categoryController = TextEditingController();
  final _sizeController = TextEditingController();
  final _brandController = TextEditingController();
  final _priceController = TextEditingController();
  final _classifier = ClassifierService();

  Uint8List? _imageBytes;
  String _imageDataUrl = '';
  bool _saving = false;
  bool _analyzing = false;

  @override
  void dispose() {
    _titleController.dispose();
    _categoryController.dispose();
    _sizeController.dispose();
    _brandController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    try {
      final file = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 600,
        imageQuality: 70,
      );
      if (file == null) return;
      final bytes = await file.readAsBytes();
      final mimeType = file.mimeType ?? 'image/jpeg';
      if (!mounted) return;
      setState(() {
        _imageBytes = bytes;
        _imageDataUrl = 'data:$mimeType;base64,${base64Encode(bytes)}';
        _categoryController.text = '';
        _analyzing = true;
      });
      final category = await _classifier.predictCategory(
        bytes,
        mimeType: mimeType,
      );
      if (!mounted) return;
      setState(() {
        _categoryController.text = category;
        _analyzing = false;
      });
    } catch (e) {
      debugPrint('Erreur lors du choix de l\'image : $e');
      if (mounted) setState(() => _analyzing = false);
    }
  }

  Future<void> _onSave() async {
    if (_imageDataUrl.isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Choisissez une image')));
      return;
    }
    if (!_formKey.currentState!.validate()) return;

    setState(() => _saving = true);
    final clothing = Clothing(
      id: '',
      title: _titleController.text.trim(),
      category: _categoryController.text,
      size: _sizeController.text.trim(),
      brand: _brandController.text.trim(),
      price: _parsePrice(_priceController.text)!,
      imageUrl: _imageDataUrl,
    );
    try {
      await ClothingService().add(clothing);
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Vêtement ajouté')));
      Navigator.of(context).pop();
    } catch (e) {
      debugPrint('Erreur ajout vêtement : $e');
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Impossible d'ajouter le vêtement")),
      );
    }
  }

  double? _parsePrice(String? text) =>
      double.tryParse((text ?? '').trim().replaceAll(',', '.'));

  String? _required(String? value) =>
      (value == null || value.trim().isEmpty) ? 'Champ obligatoire' : null;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('NOUVEAU VÊTEMENT')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            InkWell(
              onTap: _pickImage,
              child: Container(
                height: 240,
                decoration: const BoxDecoration(
                  color: AppTheme.surface,
                  border: Border.fromBorderSide(
                    BorderSide(color: AppTheme.hairline),
                  ),
                ),
                clipBehavior: Clip.antiAlias,
                child: _imageBytes == null
                    ? const Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.add_a_photo,
                            size: 40,
                            color: AppTheme.muted,
                          ),
                          SizedBox(height: 8),
                          Text('CHOISIR UNE IMAGE', style: AppTheme.labelStyle),
                        ],
                      )
                    : Image.memory(_imageBytes!, fit: BoxFit.cover),
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _titleController,
              decoration: const InputDecoration(labelText: 'Titre'),
              validator: _required,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _categoryController,
              readOnly: true,
              enabled: false,
              decoration: InputDecoration(
                labelText: 'Catégorie (automatique)',
                hintText: _analyzing ? "Analyse de l'image…" : null,
                suffixIcon: _analyzing
                    ? const Padding(
                        padding: EdgeInsets.all(12),
                        child: SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      )
                    : null,
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _sizeController,
              decoration: const InputDecoration(labelText: 'Taille'),
              validator: _required,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _brandController,
              decoration: const InputDecoration(labelText: 'Marque'),
              validator: _required,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _priceController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'^\d*[.,]?\d{0,2}')),
              ],
              decoration: const InputDecoration(
                labelText: 'Prix',
                suffixText: currency,
              ),
              validator: (value) =>
                  _parsePrice(value) == null ? 'Prix invalide' : null,
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: (_saving || _analyzing) ? null : _onSave,
              child: const Text('Valider'),
            ),
          ],
        ),
      ),
    );
  }
}
