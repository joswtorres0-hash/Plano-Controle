import 'package:mysql1/mysql1.dart';

import '../models/pagamento.dart';

class PagamentoRepository {
  final MySqlConnection conexao;

  PagamentoRepository(this.conexao);

  Future<List<Pagamento>> listar() async {
    final resultado = await conexao.query('''
      SELECT
        id_pagamento,
        despesa_id,
        data_pagamento,
        valor_pago,
        forma_pagamento,
        observacoes
      FROM pagamentos
      ORDER BY id_pagamento DESC
    ''');

    return resultado.map((linha) {
      return Pagamento(
        id: linha['id_pagamento'] as int,
        despesaId: linha['despesa_id'] as int,
        dataPagamento: linha['data_pagamento'] as DateTime?,
        valorPago: (linha['valor_pago'] as num?)?.toDouble(),
        formaPagamento: linha['forma_pagamento'] as String?,
        observacoes: linha['observacoes'] as String?,
      );
    }).toList();
  }

  Future<int> cadastrar(Pagamento pagamento) async {
    final resultado = await conexao.query(
      '''
      INSERT INTO pagamentos (
        despesa_id,
        data_pagamento,
        valor_pago,
        forma_pagamento,
        observacoes
      )
      VALUES (?, ?, ?, ?, ?)
      ''',
      [
        pagamento.despesaId,
        pagamento.dataPagamento,
        pagamento.valorPago,
        pagamento.formaPagamento,
        pagamento.observacoes,
      ],
    );

    return resultado.insertId!;
  }

  // Cadastra um pagamento após verificar o saldo da despesa.
  Future<int> cadastrarParaDespesa(Pagamento pagamento) async {
    await conexao.query('START TRANSACTION');

    try {
      final despesa = await conexao.query(
        '''
        SELECT id_despesa, valor_total
        FROM despesas
        WHERE id_despesa = ?
        FOR UPDATE
        ''',
        [pagamento.despesaId],
      );

      if (despesa.isEmpty) {
        throw Exception('Despesa não encontrada.');
      }

      final valorDespesa = (despesa.first['valor_total'] as num).toDouble();

      final pagamentos = await conexao.query(
        '''
        SELECT COALESCE(SUM(valor_pago), 0) AS total_pago
        FROM pagamentos
        WHERE despesa_id = ?
        ''',
        [pagamento.despesaId],
      );

      final totalPago = (pagamentos.first['total_pago'] as num).toDouble();

      final saldoRestante =
          ((valorDespesa * 100).round() - (totalPago * 100).round()) / 100;

      final valorPagamento = pagamento.valorPago;

      if (valorPagamento == null ||
          !valorPagamento.isFinite ||
          valorPagamento <= 0) {
        throw Exception('O valor do pagamento deve ser maior que zero.');
      }

      if ((valorPagamento * 100).round() > (saldoRestante * 100).round()) {
        throw Exception(
          'Pagamento excede o saldo restante de R\$ $saldoRestante.',
        );
      }

      final idPagamento = await cadastrar(pagamento);

      await conexao.query('COMMIT');

      return idPagamento;
    } catch (e) {
      await conexao.query('ROLLBACK');
      rethrow;
    }
  }

  Future<List<Pagamento>> listarPorDespesa(int idDespesa) async {
    final resultado = await conexao.query(
      '''
      SELECT
        id_pagamento,
        despesa_id,
        data_pagamento,
        valor_pago,
        forma_pagamento,
        observacoes
      FROM pagamentos
      WHERE despesa_id = ?
      ORDER BY data_pagamento DESC, id_pagamento DESC
      ''',
      [idDespesa],
    );

    return resultado.map((linha) {
      return Pagamento(
        id: linha['id_pagamento'] as int,
        despesaId: linha['despesa_id'] as int,
        dataPagamento: linha['data_pagamento'] as DateTime?,
        valorPago: (linha['valor_pago'] as num?)?.toDouble(),
        formaPagamento: linha['forma_pagamento'] as String?,
        observacoes: linha['observacoes'] as String?,
      );
    }).toList();
  }
}
