import 'package:mysql1/mysql1.dart';

import '../models/servico.dart';

class ServicoRepository {
  final MySqlConnection conexao;

  ServicoRepository(this.conexao);

  // Cadastra um novo serviço.
  Future<void> cadastrar(Servico servico) async {
    await conexao.query(
      '''
      INSERT INTO servicos (
        cliente,
        descricao,
        data_servico,
        valor_total,
        data_vencimento,
        status,
        observacao
      )
      VALUES (?, ?, ?, ?, ?, ?, ?)
      ''',
      [
        servico.cliente,
        servico.descricao,
        servico.dataServico?.toIso8601String().substring(0, 10),
        servico.valorTotal,
        servico.dataVencimento?.toIso8601String().substring(0, 10),
        servico.status,
        servico.observacao,
      ],
    );
  }

  // Lista todos os serviços cadastrados.
  Future<List<Servico>> listar() async {
    final resultados = await conexao.query('''
      SELECT
        id_servico,
        cliente,
        descricao,
        data_servico,
        valor_total,
        data_vencimento,
        status,
        observacao
      FROM servicos
      ORDER BY id_servico DESC
    ''');

    return resultados.map((linha) {
      return Servico(
        id: linha['id_servico'],
        cliente: linha['cliente'],
        descricao: linha['descricao'],
        dataServico: linha['data_servico'],
        valorTotal: (linha['valor_total'] as num).toDouble(),
        dataVencimento: linha['data_vencimento'],
        status: linha['status'],
        observacao: linha['observacao'],
      );
    }).toList();
  }

  // Consulta o total recebido e o saldo de cada serviço.
  Future<List<Map<String, dynamic>>> listarSituacaoFinanceira() async {
    final resultados = await conexao.query('''
      SELECT
        s.id_servico,
        s.cliente,
        s.descricao,
        s.valor_total,
        COALESCE(SUM(r.valor_recebido), 0) AS total_recebido,
        s.valor_total - COALESCE(SUM(r.valor_recebido), 0) AS saldo,
        CASE
          WHEN COALESCE(SUM(r.valor_recebido), 0) = 0
            THEN 'A receber'
          WHEN COALESCE(SUM(r.valor_recebido), 0) < s.valor_total
            THEN 'Parcial'
          WHEN COALESCE(SUM(r.valor_recebido), 0) = s.valor_total
            THEN 'Pago'
          ELSE 'Recebimento excedente'
        END AS situacao
      FROM servicos s
      LEFT JOIN recebimentos r
        ON s.id_servico = r.servicos_id_servico
      GROUP BY
        s.id_servico,
        s.cliente,
        s.descricao,
        s.valor_total
      ORDER BY s.id_servico
    ''');

    return resultados.map((linha) {
      return {
        'id': linha['id_servico'],
        'cliente': linha['cliente'],
        'descricao': linha['descricao'],
        'valor_total': (linha['valor_total'] as num).toDouble(),
        'total_recebido': (linha['total_recebido'] as num).toDouble(),
        'saldo': (linha['saldo'] as num).toDouble(),
        'situacao': linha['situacao'],
      };
    }).toList();
  }
}
