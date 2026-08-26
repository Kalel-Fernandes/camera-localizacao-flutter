import 'dart:io';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';

void main() {
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      title: 'Perfil com Foto e Localização',
      home: TelaPerfil(),
    );
  }
}

class TelaPerfil extends StatefulWidget {
  const TelaPerfil({super.key});

  @override
  State<TelaPerfil> createState() => _TelaPerfilState();
}

class _TelaPerfilState extends State<TelaPerfil> {
  File? foto;
  String localizacao = 'Localização não obtida';
  bool localizacaoObtida = false;

  // Função para tirar foto com a câmera
  Future<void> tirarFoto() async {
  final picker = ImagePicker();
  try {
    final imagem = await picker.pickImage(
      source: ImageSource.camera,
    );
    if (imagem != null) {
      setState(() {
        foto = File(imagem.path);
      });
    }
  } catch (e) {
    ('Erro ao abrir câmera: $e');
  }
}

  // Função para escolher foto da galeria
  Future<void> escolherDaGaleria() async {
    final picker = ImagePicker();
    final imagem = await picker.pickImage(
      source: ImageSource.gallery,
    );

    if (imagem != null) {
      setState(() {
        foto = File(imagem.path);
      });
    }
  }

  // Função para obter localização
  Future<void> obterLocalizacao() async {
    LocationPermission permissao =
        await Geolocator.checkPermission();

    if (permissao == LocationPermission.denied) {
      permissao = await Geolocator.requestPermission();
    }
    if (permissao == LocationPermission.denied ||
        permissao == LocationPermission.deniedForever) {
      setState(() {
        localizacao = 'Permissão de localização negada';
        localizacaoObtida = false;
      });
      return;
    }

    Position posicao = await Geolocator.getCurrentPosition();

    setState(() {
      localizacao =
          'Latitude: ${posicao.latitude.toStringAsFixed(4)}\n'
          'Longitude: ${posicao.longitude.toStringAsFixed(4)}';
      localizacaoObtida = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Perfil com Foto e Localização',
        ),
      ),

      body: Padding(
        padding: const EdgeInsets.all(16),
        child: SizedBox(
          width: double.infinity,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Foto do perfil
              CircleAvatar(
                radius: 60,
                backgroundImage:
                    foto != null ? FileImage(foto!) : null,
                child: foto == null
                    ? const Icon(
                        Icons.person,
                        size: 60,
                      )
                    : null,
              ),

              const SizedBox(height: 16),

              // Botão para tirar foto
              ElevatedButton(
                onPressed: tirarFoto,
                child: const Text(
                  'Tirar Foto',
                ),
              ),

              const SizedBox(height: 8),

              // Botão para escolher da galeria
              ElevatedButton(
                onPressed: escolherDaGaleria,
                child: const Text(
                  'Escolher da Galeria',
                ),
              ),

              const SizedBox(height: 24),

              // Ícone da localização
              Icon(
                localizacaoObtida
                    ? Icons.location_on
                    : Icons.location_searching,
                size: 50,
              ),

              const SizedBox(height: 10),

              // Localização
              Text(
                localizacao,
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 16),

              // Botão para obter localização
              ElevatedButton(
                onPressed: obterLocalizacao,
                child: const Text(
                  'Usar minha Localização',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}