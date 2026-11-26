import 'package:mysql1/mysql1.dart';

class RelatorioRepository {
  final MySqlConnection conexao;

  RelatorioRepository(this.conexao);

  // Relatório detalhado das despesas e seus pagamentos.
  Future<Result> listarFinanceiro() {
    return conexao.query('''
      SELECT
        d.id_despesa,
        d.descricao,
        d.valor_total,
        COALESCE(p.total_pago, 0) AS total_pago,
        d.valor_total - COALESCE(p.total_pago, 0) AS restante
      FROM despesas d
      LEFT JOIN (
        SELECT
          despesa_id,
          SUM(valor_pago) AS total_pago
        FROM pagamentos
        GROUP BY despesa_id
      ) p ON p.despesa_id = d.id_despesa
      ORDER BY d.id_despesa
    ''');
  }

  // Resumo financeiro geral.
  Future<Result> listarResumoFinanceiro() {
    return conexao.query('''
      SELECT
        total_recebido,
        total_pago,
        saldo_a_receber AS a_receber,
        saldo_a_pagar AS a_pagar,
        resultado_caixa
      FROM vw_resumo_financeiro
    ''');
  }
}
