import 'package:mysql1/mysql1.dart';

import '../models/despesa.dart';

class DespesaRepository {
  final MySqlConnection conexao;

  DespesaRepository(this.conexao);

  // Lista todas as despesas cadastradas.
  Future<List<Despesa>> listar() async {
    final resultado = await conexao.query('''
      SELECT
        id_despesa,
        descricao,
        valor_total,
        data_despesa,
        data_vencimento,
        status,
        situacao_despesa,
        observacao,
        usuario_id,
        categoria_despesa
      FROM despesas
      ORDER BY id_despesa DESC
    ''');

    return resultado.map((linha) {
      return Despesa(
        id: linha['id_despesa'] as int,
        descricao: linha['descricao'] as String?,
        valorTotal: (linha['valor_total'] as num).toDouble(),
        dataDespesa: linha['data_despesa'] as DateTime,
        dataVencimento: linha['data_vencimento'] as DateTime?,
        status: linha['status'] as String?,
        situacao: linha['situacao_despesa'] as String?,
        observacao: linha['observacao'] as String?,
        idUsuario: linha['usuario_id'] as int,
        categoriaDespesa: linha['categoria_despesa'] as String?,
      );
    }).toList();
  }

  // Cadastra uma nova despesa.
  Future<void> cadastrar(Despesa despesa) async {
    await conexao.query(
      '''
      INSERT INTO despesas (
        data_despesa,
        descricao,
        valor_total,
        data_vencimento,
        status,
        situacao_despesa,
        observacao,
        usuario_id,
        categoria_despesa
      )
      VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)
      ''',
      [
        despesa.dataDespesa,
        despesa.descricao,
        despesa.valorTotal,
        despesa.dataVencimento,
        despesa.status,
        despesa.situacao,
        despesa.observacao,
        despesa.idUsuario,
        despesa.categoriaDespesa,
      ],
    );
  }

  // Consulta a situação financeira de cada despesa.
  Future<List<Map<String, dynamic>>> listarSituacaoFinanceira() async {
    final resultados = await conexao.query('''
      SELECT
        d.id_despesa,
        d.descricao,
        d.valor_total,
        COALESCE(p.total_pago, 0) AS total_pago,
        d.valor_total - COALESCE(p.total_pago, 0) AS saldo,
        CASE
          WHEN COALESCE(p.total_pago, 0) = 0
            THEN 'Aguardando pagamento'
          WHEN COALESCE(p.total_pago, 0) < d.valor_total
            THEN 'Pagamento parcial'
          WHEN COALESCE(p.total_pago, 0) = d.valor_total
            THEN 'Quitado'
          ELSE 'Pagamento excedente'
        END AS situacao
      FROM despesas d
      LEFT JOIN (
        SELECT
          despesa_id,
          SUM(valor_pago) AS total_pago
        FROM pagamentos
        GROUP BY despesa_id
      ) p ON p.despesa_id = d.id_despesa
      ORDER BY d.id_despesa;
    ''');

    return resultados.map((linha) {
      return {
        'id': linha['id_despesa'],
        'descricao': linha['descricao'],
        'valor_total': (linha['valor_total'] as num).toDouble(),
        'total_pago': (linha['total_pago'] as num).toDouble(),
        'saldo': (linha['saldo'] as num).toDouble(),
        'situacao': linha['situacao'],
      };
    }).toList();
  }
}
