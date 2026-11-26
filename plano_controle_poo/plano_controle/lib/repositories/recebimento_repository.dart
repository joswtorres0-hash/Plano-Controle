import 'package:mysql1/mysql1.dart';

import '../models/recebimento.dart';

class RecebimentoRepository {
  final MySqlConnection conexao;

  RecebimentoRepository(this.conexao);

  // Cadastra um recebimento e retorna seu ID.
  Future<int> cadastrar(Recebimento recebimento) async {
    await conexao.query('START TRANSACTION');

    try {
      if (!recebimento.valorRecebido.isFinite ||
          recebimento.valorRecebido <= 0) {
        throw Exception('O valor recebido deve ser maior que zero.');
      }

      final servicos = await conexao.query(
        '''
        SELECT valor_total
        FROM servicos
        WHERE id_servico = ?
        FOR UPDATE
        ''',
        [recebimento.idServico],
      );

      if (servicos.isEmpty) {
        throw Exception('Serviço não encontrado.');
      }

      final valorTotal = (servicos.first['valor_total'] as num).toDouble();
      final valorTotalCentavos = (valorTotal * 100).round();

      final resultados = await conexao.query(
        '''
        SELECT COALESCE(SUM(valor_recebido), 0) AS total_recebido
        FROM recebimentos
        WHERE servicos_id_servico = ?
        ''',
        [recebimento.idServico],
      );

      final totalRecebido = (resultados.first['total_recebido'] as num)
          .toDouble();

      final totalRecebidoCentavos = (totalRecebido * 100).round();
      final valorRecebidoCentavos = (recebimento.valorRecebido * 100).round();

      final saldoRestanteCentavos = valorTotalCentavos - totalRecebidoCentavos;

      if (valorRecebidoCentavos > saldoRestanteCentavos) {
        final saldoRestante =
            (saldoRestanteCentavos > 0 ? saldoRestanteCentavos : 0) / 100;

        throw Exception(
          'O recebimento ultrapassa o valor total do serviço. '
          'Saldo disponível: R\$ ${saldoRestante.toStringAsFixed(2)}',
        );
      }

      final novoTotalCentavos = totalRecebidoCentavos + valorRecebidoCentavos;

      final resultadoInsercao = await conexao.query(
        '''
        INSERT INTO recebimentos (
          servicos_id_servico,
          data_recebimento,
          valor_recebido,
          forma_recebimento,
          observacoes
        )
        VALUES (?, ?, ?, ?, ?)
        ''',
        [
          recebimento.idServico,
          recebimento.dataRecebimento?.toIso8601String().substring(0, 10),
          recebimento.valorRecebido,
          recebimento.formaRecebimento,
          recebimento.observacoes,
        ],
      );

      final idRecebimento = resultadoInsercao.insertId;

      if (idRecebimento == null) {
        throw Exception('Não foi possível obter o código do recebimento.');
      }
      final novoStatus = novoTotalCentavos == valorTotalCentavos
          ? 'Pago'
          : 'Parcial';

      await conexao.query(
        '''
        UPDATE servicos
        SET status = ?
        WHERE id_servico = ?
        ''',
        [novoStatus, recebimento.idServico],
      );

      await conexao.query('COMMIT');

      return idRecebimento;
    } catch (e) {
      await conexao.query('ROLLBACK');
      rethrow;
    }
  }

  // Lista os recebimentos cadastrados.
  Future<List<Recebimento>> listar() async {
    final resultados = await conexao.query('''
      SELECT
        id_recebimento,
        servicos_id_servico,
        data_recebimento,
        valor_recebido,
        forma_recebimento,
        observacoes
      FROM recebimentos
      ORDER BY id_recebimento DESC
    ''');

    return resultados.map((linha) {
      return Recebimento(
        id: linha['id_recebimento'] as int,
        idServico: linha['servicos_id_servico'] as int,
        dataRecebimento: linha['data_recebimento'] as DateTime?,
        valorRecebido: (linha['valor_recebido'] as num).toDouble(),
        formaRecebimento: linha['forma_recebimento'] as String?,
        observacoes: linha['observacoes'] as String?,
      );
    }).toList();
  }
}
