import 'dart:convert';
import 'dart:io';

import 'package:mysql1/mysql1.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../models/documento.dart';
import '../models/documento_financeiro.dart';
import '../repositories/documento_repository.dart';

class DocumentoService {
  final MySqlConnection conexao;
  final DocumentoRepository documentoRepository;

  DocumentoService(this.conexao, this.documentoRepository);

  String _formatarData(DateTime data) {
    final dia = data.day.toString().padLeft(2, '0');
    final mes = data.month.toString().padLeft(2, '0');
    return '$dia/$mes/${data.year}';
  }

  String _formatarValor(dynamic valor) {
    final numero = double.parse(valor.toString());
    return 'R\$ ${numero.toStringAsFixed(2).replaceAll('.', ',')}';
  }

  // Tenta corrigir textos gravados com codificação UTF-8 interpretada
  // incorretamente como Latin-1.
  String _corrigirTexto(String texto) {
    if (!texto.contains('Ã') && !texto.contains('Â')) {
      return texto;
    }

    try {
      return utf8.decode(latin1.encode(texto));
    } catch (_) {
      return texto;
    }
  }

  // Gera um recibo para cada recebimento de serviço.
  Future<String> gerarReciboRecebimento(int idRecebimento) async {
    final resultado = await conexao.query(
      '''
      SELECT
        r.id_recebimento,
        r.servicos_id_servico AS id_servico,
        r.data_recebimento,
        r.valor_recebido,
        r.forma_recebimento,
        r.observacoes,
        s.cliente,
        s.descricao
      FROM recebimentos r
      INNER JOIN servicos s
        ON s.id_servico = r.servicos_id_servico
      WHERE r.id_recebimento = ?
      ''',
      [idRecebimento],
    );

    if (resultado.isEmpty) {
      throw Exception('Recebimento não encontrado.');
    }

    final linha = resultado.first;

    final arquivo = await _gerarPdf(
      tipoDocumento: ReciboRecebimento(),
      codigo: idRecebimento,
      data: linha['data_recebimento'] as DateTime,
      descricao: _corrigirTexto(linha['descricao']?.toString() ?? ''),
      valor: _formatarValor(linha['valor_recebido']),
      pessoa: _corrigirTexto(linha['cliente']?.toString() ?? ''),
      forma: _corrigirTexto(linha['forma_recebimento']?.toString() ?? ''),
      observacoes: _corrigirTexto(linha['observacoes']?.toString() ?? ''),
    );

    await documentoRepository.cadastrar(
      Documento(
        tipoDocumento: ReciboRecebimento().tipoDocumento,
        dataEnvio: DateTime.now().toUtc(),
        status: 'Gerado',
        arquivo: arquivo,
        idServico: linha['id_servico'] as int,
      ),
    );

    return arquivo;
  }

  // Gera um comprovante para cada pagamento de despesa.
  Future<String> gerarComprovantePagamento(int idPagamento) async {
    final resultado = await conexao.query(
      '''
      SELECT
        p.id_pagamento,
        p.despesa_id,
        p.data_pagamento,
        p.valor_pago,
        p.forma_pagamento,
        p.observacoes,
        d.descricao,
        d.categoria_despesa
      FROM pagamentos p
      INNER JOIN despesas d
        ON d.id_despesa = p.despesa_id
      WHERE p.id_pagamento = ?
      ''',
      [idPagamento],
    );

    if (resultado.isEmpty) {
      throw Exception('Pagamento não encontrado.');
    }

    final linha = resultado.first;

    final arquivo = await _gerarPdf(
      tipoDocumento: ComprovantePagamento(),
      codigo: idPagamento,
      data: linha['data_pagamento'] as DateTime,
      descricao: _corrigirTexto(linha['descricao']?.toString() ?? ''),
      valor: _formatarValor(linha['valor_pago']),
      pessoa: _corrigirTexto(linha['categoria_despesa']?.toString() ?? ''),
      forma: _corrigirTexto(linha['forma_pagamento']?.toString() ?? ''),
      observacoes: _corrigirTexto(linha['observacoes']?.toString() ?? ''),
    );

    await documentoRepository.cadastrar(
      Documento(
        tipoDocumento: ComprovantePagamento().tipoDocumento,
        dataEnvio: DateTime.now().toUtc(),
        status: 'Gerado',
        arquivo: arquivo,
        idDespesa: linha['despesa_id'] as int,
      ),
    );

    return arquivo;
  }

  // Regenera um recibo existente sem cadastrar outro documento.
  Future<String> regenerarReciboRecebimento({
    required int idRecebimento,
    required int idDocumento,
  }) async {
    final resultado = await conexao.query(
      '''
      SELECT
        r.data_recebimento,
        r.valor_recebido,
        r.forma_recebimento,
        r.observacoes,
        s.cliente,
        s.descricao
      FROM recebimentos r
      INNER JOIN servicos s
        ON s.id_servico = r.servicos_id_servico
      WHERE r.id_recebimento = ?
      ''',
      [idRecebimento],
    );

    if (resultado.isEmpty) {
      throw Exception('Recebimento não encontrado.');
    }

    final linha = resultado.first;

    final arquivo = await _gerarPdf(
      tipoDocumento: ReciboRecebimento(),
      codigo: idRecebimento,
      data: linha['data_recebimento'] as DateTime,
      descricao: _corrigirTexto(linha['descricao']?.toString() ?? ''),
      valor: _formatarValor(linha['valor_recebido']),
      pessoa: _corrigirTexto(linha['cliente']?.toString() ?? ''),
      forma: _corrigirTexto(linha['forma_recebimento']?.toString() ?? ''),
      observacoes: _corrigirTexto(linha['observacoes']?.toString() ?? ''),
    );

    await documentoRepository.atualizarArquivo(
      idDocumento: idDocumento,
      caminhoArquivo: arquivo,
    );

    return arquivo;
  }

  // Regenera um comprovante existente sem cadastrar outro documento.
  Future<String> regenerarComprovantePagamento({
    required int idPagamento,
    required int idDocumento,
  }) async {
    final resultado = await conexao.query(
      '''
      SELECT
        p.data_pagamento,
        p.valor_pago,
        p.forma_pagamento,
        p.observacoes,
        d.descricao,
        d.categoria_despesa
      FROM pagamentos p
      INNER JOIN despesas d
        ON d.id_despesa = p.despesa_id
      WHERE p.id_pagamento = ?
      ''',
      [idPagamento],
    );

    if (resultado.isEmpty) {
      throw Exception('Pagamento não encontrado.');
    }

    final linha = resultado.first;

    final arquivo = await _gerarPdf(
      tipoDocumento: ComprovantePagamento(),
      codigo: idPagamento,
      data: linha['data_pagamento'] as DateTime,
      descricao: _corrigirTexto(linha['descricao']?.toString() ?? ''),
      valor: _formatarValor(linha['valor_pago']),
      pessoa: _corrigirTexto(linha['categoria_despesa']?.toString() ?? ''),
      forma: _corrigirTexto(linha['forma_pagamento']?.toString() ?? ''),
      observacoes: _corrigirTexto(linha['observacoes']?.toString() ?? ''),
    );

    await documentoRepository.atualizarArquivo(
      idDocumento: idDocumento,
      caminhoArquivo: arquivo,
    );

    return arquivo;
  }

  // Cria o PDF com layout organizado.
  Future<String> _gerarPdf({
    required DocumentoFinanceiro tipoDocumento,
    required int codigo,
    required DateTime data,
    required String descricao,
    required String valor,
    required String pessoa,
    required String forma,
    required String observacoes,
  }) async {
    final diretorio = Directory('documentos');

    if (!await diretorio.exists()) {
      await diretorio.create(recursive: true);
    }

    final nomeArquivo =
        '${tipoDocumento.titulo.toLowerCase().replaceAll(' ', '_')}_$codigo.pdf';

    final caminho = '${diretorio.path}/$nomeArquivo';
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(40),
        build: (context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              // Cabeçalho.
              pw.Container(
                width: double.infinity,
                padding: const pw.EdgeInsets.symmetric(
                  horizontal: 22,
                  vertical: 24,
                ),
                decoration: const pw.BoxDecoration(
                  color: PdfColors.blue900,
                  borderRadius: pw.BorderRadius.all(pw.Radius.circular(8)),
                ),
                child: pw.Column(
                  children: [
                    pw.Text(
                      'PLANO CONTROLE',
                      style: pw.TextStyle(
                        color: PdfColors.white,
                        fontSize: 23,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                    pw.SizedBox(height: 7),
                    pw.Text(
                      'GESTÃO DE SERVIÇOS E FINANÇAS',
                      style: const pw.TextStyle(
                        color: PdfColors.white,
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
              ),

              pw.SizedBox(height: 30),

              // Título.
              pw.Center(
                child: pw.Text(
                  tipoDocumento.titulo,
                  textAlign: pw.TextAlign.center,
                  style: pw.TextStyle(
                    fontSize: 18,
                    fontWeight: pw.FontWeight.bold,
                    color: PdfColors.blue900,
                  ),
                ),
              ),

              pw.SizedBox(height: 22),

              // Identificação do documento.
              pw.Container(
                width: double.infinity,
                padding: const pw.EdgeInsets.all(15),
                decoration: pw.BoxDecoration(
                  color: PdfColors.grey100,
                  border: pw.Border.all(color: PdfColors.grey300),
                  borderRadius: const pw.BorderRadius.all(
                    pw.Radius.circular(6),
                  ),
                ),
                child: pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text(
                          'DOCUMENTO Nº',
                          style: pw.TextStyle(
                            fontSize: 8,
                            color: PdfColors.grey700,
                            fontWeight: pw.FontWeight.bold,
                          ),
                        ),
                        pw.SizedBox(height: 5),
                        pw.Text(
                          codigo.toString(),
                          style: pw.TextStyle(
                            fontSize: 14,
                            fontWeight: pw.FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.end,
                      children: [
                        pw.Text(
                          'DATA',
                          style: pw.TextStyle(
                            fontSize: 8,
                            color: PdfColors.grey700,
                            fontWeight: pw.FontWeight.bold,
                          ),
                        ),
                        pw.SizedBox(height: 5),
                        pw.Text(
                          _formatarData(data),
                          style: pw.TextStyle(
                            fontSize: 12,
                            fontWeight: pw.FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              pw.SizedBox(height: 25),

              pw.Text(
                'INFORMAÇÕES DO LANÇAMENTO',
                style: pw.TextStyle(
                  fontSize: 11,
                  fontWeight: pw.FontWeight.bold,
                  color: PdfColors.blue900,
                ),
              ),

              pw.Divider(color: PdfColors.grey400),

              pw.SizedBox(height: 13),

              _campoPdf('Descrição', descricao),
              pw.SizedBox(height: 16),

              _campoPdf(tipoDocumento.rotuloPessoa, pessoa),
              pw.SizedBox(height: 16),

              _campoPdf(tipoDocumento.rotuloForma, forma),

              if (observacoes.trim().isNotEmpty) ...[
                pw.SizedBox(height: 16),
                _campoPdf('Observações', observacoes),
              ],

              pw.SizedBox(height: 28),

              // Valor em destaque.
              pw.Container(
                width: double.infinity,
                padding: const pw.EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 22,
                ),
                decoration: pw.BoxDecoration(
                  color: PdfColors.blue50,
                  border: pw.Border.all(color: PdfColors.blue200),
                  borderRadius: const pw.BorderRadius.all(
                    pw.Radius.circular(8),
                  ),
                ),
                child: pw.Column(
                  children: [
                    pw.Text(
                      tipoDocumento.rotuloValor,
                      style: pw.TextStyle(
                        fontSize: 10,
                        fontWeight: pw.FontWeight.bold,
                        color: PdfColors.blue900,
                      ),
                    ),
                    pw.SizedBox(height: 9),
                    pw.Text(
                      valor,
                      style: pw.TextStyle(
                        fontSize: 25,
                        fontWeight: pw.FontWeight.bold,
                        color: PdfColors.blue900,
                      ),
                    ),
                  ],
                ),
              ),

              pw.Spacer(),

              // Assinatura.
              pw.Center(
                child: pw.SizedBox(
                  width: 230,
                  child: pw.Column(
                    children: [
                      pw.Divider(color: PdfColors.grey700),
                      pw.Text(
                        'Assinatura',
                        style: const pw.TextStyle(
                          fontSize: 9,
                          color: PdfColors.grey800,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              pw.SizedBox(height: 22),
              pw.Divider(color: PdfColors.grey400),

              // Rodapé.
              pw.Center(
                child: pw.Text(
                  ' '
                  '',
                  textAlign: pw.TextAlign.center,
                  style: const pw.TextStyle(
                    fontSize: 8,
                    color: PdfColors.grey700,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );

    final arquivo = File(caminho);
    await arquivo.writeAsBytes(await pdf.save());

    return caminho;
  }

  pw.Widget _campoPdf(String rotulo, String conteudo) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(
          rotulo,
          style: pw.TextStyle(
            fontSize: 9,
            fontWeight: pw.FontWeight.bold,
            color: PdfColors.grey700,
          ),
        ),
        pw.SizedBox(height: 5),
        pw.Text(
          conteudo.isEmpty ? 'Não informado' : conteudo,
          style: const pw.TextStyle(fontSize: 11, color: PdfColors.black),
        ),
      ],
    );
  }
}
