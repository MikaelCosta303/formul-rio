import 'package:flutter/material.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';

void main() {
  runApp(const MaterialApp(
    home: TelaInicial(),
    debugShowCheckedModeBanner: false,
  ));
}

// ───────── Classe 1 ─────────
class Curriculo {
  String nome;
  String escolaridade;
  String projetos;
  String recomendacoes;
  String outras;
  String? imagem;
  List<String> extras;

  Curriculo({
    required this.nome,
    required this.escolaridade,
    required this.projetos,
    required this.recomendacoes,
    required this.outras,
    required this.extras,
    this.imagem,
  });
}

// ───────── Classe 2 ─────────
class TelaInicial extends StatefulWidget {
  const TelaInicial({super.key});

  @override
  State<TelaInicial> createState() => _TelaInicialState();
}

class _TelaInicialState extends State<TelaInicial> {
  Curriculo? curriculo;

  void adicionarOuEditar() async {
    final resultado = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => FormularioCurriculo(curriculo: curriculo),
      ),
    );

    if (resultado != null) {
      setState(() {
        curriculo = resultado;
      });
    }
  }

  Widget infoBox(String titulo, String valor) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              titulo,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.blue,
              ),
            ),
            const SizedBox(height: 5),
            Text(valor),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Currículo"),
        backgroundColor: Colors.blue,
        centerTitle: true,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 10),
            child: GestureDetector(
              onTap: adicionarOuEditar,
              child: const CircleAvatar(
                radius: 16,
                backgroundColor: Colors.white,
                child: Icon(
                  Icons.add,
                  color: Colors.blue,
                  size: 20,
                ),
              ),
            ),
          )
        ],
      ),
      body: curriculo == null
          ? const Center(
              child: Text("Clique no + para criar seu currículo"),
            )
          : Padding(
              padding: const EdgeInsets.all(16),
              child: ListView(
                children: [
                  Center(
                    child: CircleAvatar(
                      radius: 60,
                      backgroundImage: curriculo!.imagem != null
                          ? FileImage(File(curriculo!.imagem!))
                          : null,
                      child: curriculo!.imagem == null
                          ? const Icon(Icons.person, size: 40)
                          : null,
                    ),
                  ),
                  const SizedBox(height: 20),
                  infoBox("Nome", curriculo!.nome),
                  infoBox("Escolaridade", curriculo!.escolaridade),
                  infoBox("Projetos", curriculo!.projetos),
                  infoBox("Recomendações", curriculo!.recomendacoes),
                  infoBox("Outras informações", curriculo!.outras),

                  // EXTRAS
                  ...curriculo!.extras
                      .map((e) => infoBox("Extra", e))
                      .toList(),
                ],
              ),
            ),
    );
  }
}

// ───────── Classe 3 ─────────
class FormularioCurriculo extends StatefulWidget {
  final Curriculo? curriculo;

  const FormularioCurriculo({super.key, this.curriculo});

  @override
  State<FormularioCurriculo> createState() =>
      _FormularioCurriculoState();
}

class _FormularioCurriculoState extends State<FormularioCurriculo> {
  final nome = TextEditingController();
  final escolaridade = TextEditingController();
  final projetos = TextEditingController();
  final recomendacoes = TextEditingController();
  final outras = TextEditingController();

  List<TextEditingController> camposExtras = [];

  String? imagem;

  @override
  void initState() {
    super.initState();

    if (widget.curriculo != null) {
      nome.text = widget.curriculo!.nome;
      escolaridade.text = widget.curriculo!.escolaridade;
      projetos.text = widget.curriculo!.projetos;
      recomendacoes.text = widget.curriculo!.recomendacoes;
      outras.text = widget.curriculo!.outras;
      imagem = widget.curriculo!.imagem;

      // carregar extras
      camposExtras = widget.curriculo!.extras
          .map((e) => TextEditingController(text: e))
          .toList();
    }
  }

  Future<void> escolherImagem() async {
    final picker = ImagePicker();
    final img = await picker.pickImage(source: ImageSource.gallery);

    if (img != null) {
      setState(() {
        imagem = img.path;
      });
    }
  }

  void adicionarCampoExtra() {
    setState(() {
      camposExtras.add(TextEditingController());
    });
  }

  void salvar() {
    Navigator.pop(
      context,
      Curriculo(
        nome: nome.text,
        escolaridade: escolaridade.text,
        projetos: projetos.text,
        recomendacoes: recomendacoes.text,
        outras: outras.text,
        imagem: imagem,
        extras: camposExtras.map((e) => e.text).toList(),
      ),
    );
  }

  Widget campo(String texto, TextEditingController c,
      {int linhas = 1}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: c,
        maxLines: linhas,
        decoration: InputDecoration(
          labelText: texto,
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Editar Currículo"),
        backgroundColor: Colors.blue,
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          children: [
            Center(
              child: GestureDetector(
                onTap: escolherImagem,
                child: CircleAvatar(
                  radius: 50,
                  backgroundImage:
                      imagem != null ? FileImage(File(imagem!)) : null,
                  child: imagem == null
                      ? const Icon(Icons.add_a_photo)
                      : null,
                ),
              ),
            ),
            const SizedBox(height: 20),

            campo("Nome", nome),
            campo("Escolaridade", escolaridade),
            campo("Projetos", projetos, linhas: 3),
            campo("Recomendações", recomendacoes, linhas: 3),
            campo("Outras informações", outras, linhas: 3),

            const SizedBox(height: 10),

            const Text(
              "Campos extras",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 10),

            ...camposExtras.map((controller) {
              return campo("Informação extra", controller, linhas: 2);
            }).toList(),

            const SizedBox(height: 10),

            ElevatedButton.icon(
              onPressed: adicionarCampoExtra,
              icon: const Icon(Icons.add),
              label: const Text("Adicionar campo"),
            ),

            const SizedBox(height: 20),

            ElevatedButton(
              onPressed: salvar,
              child: const Text("Salvar"),
            )
          ],
        ),
      ),
    );
  }
}