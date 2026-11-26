import 'package:mysql1/mysql1.dart';

import '../models/documento.dart';

class DocumentoRepository {
  final MySqlConnection conexao;

  DocumentoRepository(this.conexao);

  Future<List<Documento>> listar() async {
    final resultado = await conexao.query('''
      SELECT
        id_documento,
        tipo_documento,
        data_envio,
        status,
        arquivo,
        servico_id,
        despesa_id
      FROM documentos
      ORDER BY id_documento DESC
    ''');

    return resultado.map((linha) {
      return Documento(
        id: linha['id_documento'] as int,
        tipoDocumento: linha['tipo_documento'] as String?,
        dataEnvio: linha['data_envio'] as DateTime?,
        status: linha['status'] as String?,
        arquivo: linha['arquivo'] as String?,
        idServico: linha['servico_id'] as int?,
        idDespesa: linha['despesa_id'] as int?,
      );
    }).toList();
  }

  Future<int> cadastrar(Documento documento) async {
    final resultado = await conexao.query(
      '''
      INSERT INTO documentos (
        tipo_documento,
        data_envio,
        status,
        arquivo,
        servico_id,
        despesa_id
      )
      VALUES (?, ?, ?, ?, ?, ?)
      ''',
      [
        documento.tipoDocumento,
        documento.dataEnvio,
        documento.status,
        documento.arquivo,
        documento.idServico,
        documento.idDespesa,
      ],
    );

    return resultado.insertId!;
  }

  Future<List<Documento>> listarPorDespesa(int idDespesa) async {
    final resultado = await conexao.query(
      '''
      SELECT
        id_documento,
        tipo_documento,
        data_envio,
        status,
        arquivo,
        servico_id,
        despesa_id
      FROM documentos
      WHERE despesa_id = ?
      ORDER BY id_documento DESC
      ''',
      [idDespesa],
    );

    return resultado.map((linha) {
      return Documento(
        id: linha['id_documento'] as int,
        tipoDocumento: linha['tipo_documento'] as String?,
        dataEnvio: linha['data_envio'] as DateTime?,
        status: linha['status'] as String?,
        arquivo: linha['arquivo'] as String?,
        idServico: linha['servico_id'] as int?,
        idDespesa: linha['despesa_id'] as int?,
      );
    }).toList();
  }

  Future<List<Documento>> listarPorServico(int idServico) async {
    final resultado = await conexao.query(
      '''
      SELECT
        id_documento,
        tipo_documento,
        data_envio,
        status,
        arquivo,
        servico_id,
        despesa_id
      FROM documentos
      WHERE servico_id = ?
      ORDER BY id_documento DESC
      ''',
      [idServico],
    );

    return resultado.map((linha) {
      return Documento(
        id: linha['id_documento'] as int,
        tipoDocumento: linha['tipo_documento'] as String?,
        dataEnvio: linha['data_envio'] as DateTime?,
        status: linha['status'] as String?,
        arquivo: linha['arquivo'] as String?,
        idServico: linha['servico_id'] as int?,
        idDespesa: linha['despesa_id'] as int?,
      );
    }).toList();
  }

  Future<void> atualizarArquivo({
    required int idDocumento,
    required String caminhoArquivo,
  }) async {
    final resultado = await conexao.query(
      '''
      UPDATE documentos
      SET arquivo = ?, status = 'Gerado'
      WHERE id_documento = ?
      ''',
      [caminhoArquivo, idDocumento],
    );

    if (resultado.affectedRows == 0) {
      final consulta = await conexao.query(
        '''
        SELECT id_documento
        FROM documentos
        WHERE id_documento = ?
        ''',
        [idDocumento],
      );

      if (consulta.isEmpty) {
        throw Exception(
          'Documento $idDocumento não encontrado para atualização.',
        );
      }
    }
  }
}
