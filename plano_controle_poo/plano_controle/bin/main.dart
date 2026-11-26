import 'dart:io';

import 'package:plano_controle/database/conexao.dart';
import 'package:plano_controle/models/despesa.dart';
import 'package:plano_controle/models/pagamento.dart';
import 'package:plano_controle/models/recebimento.dart';
import 'package:plano_controle/models/servico.dart';
import 'package:plano_controle/models/usuario.dart';
import 'package:plano_controle/repositories/despesa_repository.dart';
import 'package:plano_controle/repositories/documento_repository.dart';
import 'package:plano_controle/repositories/pagamento_repository.dart';
import 'package:plano_controle/repositories/recebimento_repository.dart';
import 'package:plano_controle/repositories/relatorio_repository.dart';
import 'package:plano_controle/repositories/servico_repository.dart';
import 'package:plano_controle/repositories/usuario_repository.dart';
import 'package:plano_controle/services/documento_service.dart';
import 'package:plano_controle/services/senha_service.dart';
import 'package:plano_controle/services/usuario_service.dart';

// Realiza o login do proprietário.
Future<Usuario?> solicitarLogin(UsuarioService usuarioService) async {
  for (var tentativa = 1; tentativa <= 3; tentativa++) {
    print('\n================================');
    print('       LOGIN - PLANO CONTROLE');
    print('================================');

    stdout.write('E-mail: ');
    final email = stdin.readLineSync() ?? '';

    stdout.write('Senha: ');
    final senha = stdin.readLineSync() ?? '';

    final usuario = await usuarioService.fazerLogin(email: email, senha: senha);

    if (usuario != null) {
      return usuario;
    }

    print('\nE-mail ou senha incorretos.');
    print('Tentativa $tentativa de 3.');
  }

  print('\nLimite de tentativas atingido.');
  return null;
}

// Cadastra um serviço.
Future<void> cadastrarServico(ServicoRepository repository) async {
  print('\n========== CADASTRAR SERVIÇO ==========');

  stdout.write('Nome do solicitante: ');
  final cliente = stdin.readLineSync() ?? '';

  if (cliente.trim().isEmpty) {
    print('Informe o nome do solicitante.');
    return;
  }

  stdout.write('Descrição do serviço: ');
  final descricao = stdin.readLineSync();

  stdout.write('Data do serviço (AAAA-MM-DD): ');
  final dataServico = DateTime.tryParse(stdin.readLineSync() ?? '');

  if (dataServico == null) {
    print('Data do serviço inválida.');
    return;
  }

  stdout.write('Valor total do serviço: R\$ ');
  final valorTexto = (stdin.readLineSync() ?? '').replaceAll(',', '.');
  final valorTotal = double.tryParse(valorTexto);

  if (valorTotal == null || !valorTotal.isFinite || valorTotal <= 0) {
    print('Informe um valor válido maior que zero.');
    return;
  }

  stdout.write('Data de vencimento (AAAA-MM-DD): ');
  final dataVencimento = DateTime.tryParse(stdin.readLineSync() ?? '');

  if (dataVencimento == null) {
    print('Data de vencimento inválida.');
    return;
  }

  stdout.write('Observações: ');
  final observacao = stdin.readLineSync();

  final servico = Servico(
    cliente: cliente.trim(),
    descricao: descricao,
    dataServico: dataServico,
    valorTotal: valorTotal,
    dataVencimento: dataVencimento,
    status: 'A receber',
    observacao: observacao,
  );

  await repository.cadastrar(servico);

  print('\nServiço cadastrado com sucesso!');
}

// Consulta os serviços cadastrados.
Future<void> consultarServicos(ServicoRepository repository) async {
  final servicos = await repository.listar();

  if (servicos.isEmpty) {
    print('Nenhum serviço cadastrado.');
    return;
  }

  print('\n========== SERVIÇOS CADASTRADOS ==========');

  for (final servico in servicos) {
    print('\nServiço: ${servico.id}');
    print('Solicitante: ${servico.cliente}');
    print('Descrição: ${servico.descricao ?? "Não informada"}');
    print('Valor: R\$ ${servico.valorTotal.toStringAsFixed(2)}');
    print('Status: ${servico.status ?? "Não informado"}');
    print('------------------------------------------');
  }
}

// Cadastra um recebimento e gera automaticamente o recibo em PDF.
Future<void> cadastrarRecebimento(
  RecebimentoRepository repository,
  DocumentoService documentoService,
) async {
  print('\n========== CADASTRAR RECEBIMENTO ==========');

  stdout.write('Código do serviço: ');
  final idServico = int.tryParse(stdin.readLineSync() ?? '');

  if (idServico == null || idServico <= 0) {
    print('Código do serviço inválido.');
    return;
  }

  stdout.write('Valor recebido: R\$ ');
  final valorTexto = (stdin.readLineSync() ?? '').replaceAll(',', '.');
  final valor = double.tryParse(valorTexto);

  if (valor == null || !valor.isFinite || valor <= 0) {
    print('Informe um valor válido maior que zero.');
    return;
  }

  stdout.write('Data do recebimento (AAAA-MM-DD): ');
  final dataRecebimento = DateTime.tryParse(stdin.readLineSync() ?? '');

  if (dataRecebimento == null) {
    print('Data do recebimento inválida.');
    return;
  }

  stdout.write('Forma de recebimento: ');
  final forma = stdin.readLineSync()?.trim();

  if (forma == null || forma.isEmpty) {
    print('A forma de recebimento é obrigatória.');
    return;
  }

  stdout.write('Observações: ');
  final observacoes = stdin.readLineSync();

  final recebimento = Recebimento(
    idServico: idServico,
    dataRecebimento: DateTime.utc(
      dataRecebimento.year,
      dataRecebimento.month,
      dataRecebimento.day,
    ),
    valorRecebido: valor,
    formaRecebimento: forma,
    observacoes: observacoes,
  );

  try {
    final idRecebimento = await repository.cadastrar(recebimento);

    print('\nRecebimento cadastrado com sucesso!');
    print('Código do recebimento: $idRecebimento');

    final arquivo = await documentoService.gerarReciboRecebimento(
      idRecebimento,
    );

    print('Recibo PDF gerado: $arquivo');
  } catch (e) {
    print('\nErro ao registrar o recebimento ou gerar o recibo: $e');
    print('Se o recebimento já foi confirmado, ele continua registrado.');
  }
}

// Consulta os recebimentos.
Future<void> consultarRecebimentos(RecebimentoRepository repository) async {
  final recebimentos = await repository.listar();

  if (recebimentos.isEmpty) {
    print('Nenhum recebimento cadastrado.');
    return;
  }

  print('\n========== RECEBIMENTOS ==========');

  for (final recebimento in recebimentos) {
    print(
      'Recebimento: ${recebimento.id} '
      '| Serviço: ${recebimento.idServico} '
      '| Valor: R\$ ${recebimento.valorRecebido.toStringAsFixed(2)} '
      '| Forma: ${recebimento.formaRecebimento}',
    );
  }
}

// Cadastra uma despesa vinculada ao proprietário logado.
Future<void> cadastrarDespesa(
  DespesaRepository repository,
  Usuario usuarioLogado,
) async {
  print('\n========== CADASTRAR DESPESA ==========');

  stdout.write('Descrição da despesa: ');
  final descricao = stdin.readLineSync() ?? '';

  if (descricao.trim().isEmpty) {
    print('Informe a descrição da despesa.');
    return;
  }

  stdout.write('Valor total: R\$ ');
  final valorTexto = (stdin.readLineSync() ?? '').replaceAll(',', '.');
  final valor = double.tryParse(valorTexto);

  if (valor == null || !valor.isFinite || valor <= 0) {
    print('Informe um valor válido maior que zero.');
    return;
  }

  stdout.write('Data da despesa (AAAA-MM-DD): ');
  final dataDespesa = DateTime.tryParse(stdin.readLineSync() ?? '');

  if (dataDespesa == null) {
    print('Data da despesa inválida.');
    return;
  }

  stdout.write('Data de vencimento (AAAA-MM-DD): ');
  final dataVencimento = DateTime.tryParse(stdin.readLineSync() ?? '');

  if (dataVencimento == null) {
    print('Data de vencimento inválida.');
    return;
  }

  stdout.write('Categoria da despesa: ');
  final categoria = stdin.readLineSync();

  stdout.write('Observações: ');
  final observacao = stdin.readLineSync();

  final idUsuario = usuarioLogado.id;

  if (idUsuario == null) {
    print('Não foi possível identificar o proprietário logado.');
    return;
  }

  final despesa = Despesa(
    descricao: descricao.trim(),
    valorTotal: valor,
    dataDespesa: DateTime.utc(
      dataDespesa.year,
      dataDespesa.month,
      dataDespesa.day,
    ),
    dataVencimento: DateTime.utc(
      dataVencimento.year,
      dataVencimento.month,
      dataVencimento.day,
    ),
    status: 'Pendente',
    situacao: 'Aguardando pagamento',
    observacao: observacao,
    idUsuario: idUsuario,
    categoriaDespesa: categoria,
  );

  await repository.cadastrar(despesa);

  print('\nDespesa cadastrada com sucesso!');
}

// Consulta as despesas.
Future<void> consultarDespesas(DespesaRepository repository) async {
  final despesas = await repository.listar();

  if (despesas.isEmpty) {
    print('Nenhuma despesa cadastrada.');
    return;
  }

  print('\n========== DESPESAS CADASTRADAS ==========');

  for (final despesa in despesas) {
    print(
      'Despesa: ${despesa.id} '
      '| Descrição: ${despesa.descricao} '
      '| Valor: R\$ ${despesa.valorTotal.toStringAsFixed(2)} '
      '| Categoria: ${despesa.categoriaDespesa ?? "Não informada"}',
    );
  }
}

// Cadastra um pagamento e gera automaticamente o comprovante em PDF.
Future<void> cadastrarPagamento(
  PagamentoRepository repository,
  DocumentoService documentoService,
) async {
  print('\n========== CADASTRAR PAGAMENTO ==========');

  stdout.write('Código da despesa: ');
  final idDespesa = int.tryParse(stdin.readLineSync() ?? '');

  if (idDespesa == null || idDespesa <= 0) {
    print('Código da despesa inválido.');
    return;
  }

  stdout.write('Valor do pagamento: R\$ ');
  final valorTexto = (stdin.readLineSync() ?? '').replaceAll(',', '.');
  final valor = double.tryParse(valorTexto);

  if (valor == null || !valor.isFinite || valor <= 0) {
    print('Informe um valor válido maior que zero.');
    return;
  }

  stdout.write('Data do pagamento (AAAA-MM-DD): ');
  final dataPagamento = DateTime.tryParse(stdin.readLineSync() ?? '');

  if (dataPagamento == null) {
    print('Data do pagamento inválida.');
    return;
  }

  stdout.write('Forma de pagamento: ');
  final forma = stdin.readLineSync()?.trim();

  if (forma == null || forma.isEmpty) {
    print('A forma de pagamento é obrigatória.');
    return;
  }

  stdout.write('Observações: ');
  final observacoes = stdin.readLineSync();

  final pagamento = Pagamento(
    despesaId: idDespesa,
    dataPagamento: DateTime.utc(
      dataPagamento.year,
      dataPagamento.month,
      dataPagamento.day,
    ),
    valorPago: valor,
    formaPagamento: forma,
    observacoes: observacoes,
  );

  try {
    final idPagamento = await repository.cadastrarParaDespesa(pagamento);

    print('\nPagamento cadastrado com sucesso!');
    print('Código do pagamento: $idPagamento');

    final arquivo = await documentoService.gerarComprovantePagamento(
      idPagamento,
    );

    print('Comprovante PDF gerado: $arquivo');
  } catch (e) {
    print('\nErro ao registrar o pagamento ou gerar o comprovante: $e');
    print('Se o pagamento já foi confirmado, ele continua registrado.');
  }
}

// Consulta os pagamentos realizados.
Future<void> consultarPagamentos(PagamentoRepository repository) async {
  final pagamentos = await repository.listar();

  if (pagamentos.isEmpty) {
    print('Nenhum pagamento cadastrado.');
    return;
  }

  print('\n========== PAGAMENTOS REALIZADOS ==========');

  for (final pagamento in pagamentos) {
    print(
      'Pagamento: ${pagamento.id} '
      '| Despesa: ${pagamento.despesaId} '
      '| Valor: R\$ ${pagamento.valorPago?.toStringAsFixed(2) ?? "0.00"} '
      '| Forma: ${pagamento.formaPagamento ?? "Não informada"}',
    );
  }
}

// Consulta os documentos cadastrados.
Future<void> consultarDocumentos(DocumentoRepository repository) async {
  final documentos = await repository.listar();

  if (documentos.isEmpty) {
    print('Nenhum documento cadastrado.');
    return;
  }

  print('\n========== DOCUMENTOS ==========');

  for (final documento in documentos) {
    final vinculo = documento.idDespesa != null
        ? 'Despesa: ${documento.idDespesa}'
        : 'Serviço: ${documento.idServico}';

    print(
      'Documento: ${documento.id} '
      '| Tipo: ${documento.tipoDocumento ?? "Não informado"} '
      '| Status: ${documento.status ?? "Não informado"} '
      '| $vinculo',
    );

    print('Arquivo: ${documento.arquivo ?? "Não informado"}');
  }
}

// Consulta a situação financeira dos serviços.
Future<void> consultarSituacaoServicos(ServicoRepository repository) async {
  final situacoes = await repository.listarSituacaoFinanceira();

  if (situacoes.isEmpty) {
    print('Nenhum serviço cadastrado.');
    return;
  }

  print('\n========== SITUAÇÃO FINANCEIRA DOS SERVIÇOS ==========');

  for (final servico in situacoes) {
    final valorTotal = (servico['valor_total'] as num).toDouble();
    final totalRecebido = (servico['total_recebido'] as num).toDouble();
    final saldo = (servico['saldo'] as num).toDouble();

    print('\nServiço: ${servico['id']}');
    print('Solicitante: ${servico['cliente']}');
    print('Descrição: ${servico['descricao']}');
    print('Valor do serviço: R\$ ${valorTotal.toStringAsFixed(2)}');
    print('Total recebido: R\$ ${totalRecebido.toStringAsFixed(2)}');
    print('Saldo a receber: R\$ ${saldo.toStringAsFixed(2)}');
    print('Situação: ${servico['situacao']}');
    print('----------------------------------------------------');
  }
}

// Consulta a situação financeira das despesas.
Future<void> consultarSituacaoDespesas(DespesaRepository repository) async {
  final situacoes = await repository.listarSituacaoFinanceira();

  if (situacoes.isEmpty) {
    print('Nenhuma despesa cadastrada.');
    return;
  }

  print('\n========== SITUAÇÃO FINANCEIRA DAS DESPESAS ==========');

  for (final despesa in situacoes) {
    final valorTotal = (despesa['valor_total'] as num).toDouble();
    final totalPago = (despesa['total_pago'] as num).toDouble();
    final saldo = (despesa['saldo'] as num).toDouble();

    print('\nDespesa: ${despesa['id']}');
    print('Descrição: ${despesa['descricao']}');
    print('Valor da despesa: R\$ ${valorTotal.toStringAsFixed(2)}');
    print('Total pago: R\$ ${totalPago.toStringAsFixed(2)}');

    if (saldo < 0) {
      print('Valor pago a mais: R\$ ${(-saldo).toStringAsFixed(2)}');
    } else {
      print('Saldo restante: R\$ ${saldo.toStringAsFixed(2)}');
    }

    print('Situação: ${despesa['situacao']}');
    print('----------------------------------------------------');
  }
}

// Exibe o relatório financeiro geral.
Future<void> consultarRelatorioFinanceiro(
  RelatorioRepository repository,
) async {
  final resumo = await repository.listarResumoFinanceiro();

  if (resumo.isEmpty) {
    print('Não foi possível gerar o relatório.');
    return;
  }

  final linha = resumo.first;

  final recebido = (linha['total_recebido'] as num).toDouble();
  final pago = (linha['total_pago'] as num).toDouble();
  final receber = (linha['a_receber'] as num).toDouble();
  final pagar = (linha['a_pagar'] as num).toDouble();
  final resultado = (linha['resultado_caixa'] as num).toDouble();

  print('\n========== RELATÓRIO FINANCEIRO ==========');
  print('Total recebido: R\$ ${recebido.toStringAsFixed(2)}');
  print('Total pago: R\$ ${pago.toStringAsFixed(2)}');
  print('A receber: R\$ ${receber.toStringAsFixed(2)}');
  print('A pagar: R\$ ${pagar.toStringAsFixed(2)}');
  print('------------------------------------------');
  print('RESULTADO DE CAIXA: R\$ ${resultado.toStringAsFixed(2)}');
  print('==========================================');
}

// Submenu de serviços.
Future<void> menuServicos(ServicoRepository repository) async {
  int opcao = -1;

  do {
    print('\n========== SERVIÇOS ==========');
    print('1 - Cadastrar serviço');
    print('2 - Consultar serviços');
    print('3 - Situação financeira dos serviços');
    print('0 - Voltar');

    stdout.write('Escolha uma opção: ');
    opcao = int.tryParse(stdin.readLineSync() ?? '') ?? -1;

    switch (opcao) {
      case 1:
        await cadastrarServico(repository);
        break;
      case 2:
        await consultarServicos(repository);
        break;
      case 3:
        await consultarSituacaoServicos(repository);
        break;
      case 0:
        break;
      default:
        print('\nOpção inválida.');
    }
  } while (opcao != 0);
}

// Submenu de despesas.
Future<void> menuDespesas(
  DespesaRepository repository,
  Usuario usuarioLogado,
) async {
  int opcao = -1;

  do {
    print('\n========== DESPESAS ==========');
    print('1 - Cadastrar despesa');
    print('2 - Consultar despesas');
    print('3 - Situação financeira das despesas');
    print('0 - Voltar');

    stdout.write('Escolha uma opção: ');
    opcao = int.tryParse(stdin.readLineSync() ?? '') ?? -1;

    switch (opcao) {
      case 1:
        await cadastrarDespesa(repository, usuarioLogado);
        break;
      case 2:
        await consultarDespesas(repository);
        break;
      case 3:
        await consultarSituacaoDespesas(repository);
        break;
      case 0:
        break;
      default:
        print('\nOpção inválida.');
    }
  } while (opcao != 0);
}

// Submenu de pagamentos.
Future<void> menuPagamentos(
  PagamentoRepository repository,
  DocumentoService documentoService,
) async {
  int opcao = -1;

  do {
    print('\n========== PAGAMENTOS ==========');
    print('1 - Cadastrar pagamento');
    print('2 - Consultar pagamentos realizados');
    print('0 - Voltar');

    stdout.write('Escolha uma opção: ');
    opcao = int.tryParse(stdin.readLineSync() ?? '') ?? -1;

    switch (opcao) {
      case 1:
        await cadastrarPagamento(repository, documentoService);
        break;
      case 2:
        await consultarPagamentos(repository);
        break;
      case 0:
        break;
      default:
        print('\nOpção inválida.');
    }
  } while (opcao != 0);
}

// Submenu de recebimentos.
Future<void> menuRecebimentos(
  RecebimentoRepository repository,
  DocumentoService documentoService,
) async {
  int opcao = -1;

  do {
    print('\n========== RECEBIMENTOS ==========');
    print('1 - Cadastrar recebimento');
    print('2 - Consultar recebimentos');
    print('0 - Voltar');

    stdout.write('Escolha uma opção: ');
    opcao = int.tryParse(stdin.readLineSync() ?? '') ?? -1;

    switch (opcao) {
      case 1:
        await cadastrarRecebimento(repository, documentoService);
        break;
      case 2:
        await consultarRecebimentos(repository);
        break;
      case 0:
        break;
      default:
        print('\nOpção inválida.');
    }
  } while (opcao != 0);
}

// Submenu de documentos.
Future<void> menuDocumentos(DocumentoRepository repository) async {
  int opcao = -1;

  do {
    print('\n========== DOCUMENTOS ==========');
    print('1 - Consultar documentos');
    print('0 - Voltar');

    stdout.write('Escolha uma opção: ');
    opcao = int.tryParse(stdin.readLineSync() ?? '') ?? -1;

    switch (opcao) {
      case 1:
        await consultarDocumentos(repository);
        break;
      case 0:
        break;
      default:
        print('\nOpção inválida.');
    }
  } while (opcao != 0);
}

// Submenu de relatórios.
Future<void> menuRelatorios(RelatorioRepository repository) async {
  int opcao = -1;

  do {
    print('\n========== RELATÓRIOS ==========');
    print('1 - Relatório financeiro');
    print('0 - Voltar');

    stdout.write('Escolha uma opção: ');
    opcao = int.tryParse(stdin.readLineSync() ?? '') ?? -1;

    switch (opcao) {
      case 1:
        await consultarRelatorioFinanceiro(repository);
        break;
      case 0:
        break;
      default:
        print('\nOpção inválida.');
    }
  } while (opcao != 0);
}

// Inicialização do sistema.
Future<void> main() async {
  final conexao = await Conexao().abrir();

  try {
    final usuarioRepository = UsuarioRepository(conexao);
    final servicoRepository = ServicoRepository(conexao);
    final recebimentoRepository = RecebimentoRepository(conexao);
    final despesaRepository = DespesaRepository(conexao);
    final pagamentoRepository = PagamentoRepository(conexao);
    final documentoRepository = DocumentoRepository(conexao);

    final documentoService = DocumentoService(conexao, documentoRepository);
    final relatorioRepository = RelatorioRepository(conexao);

    final senhaService = SenhaService();
    final usuarioService = UsuarioService(usuarioRepository, senhaService);

    print('\nConectado ao MySQL com sucesso!');

    final usuarioLogado = await solicitarLogin(usuarioService);

    if (usuarioLogado == null) {
      print('Acesso não autorizado. Encerrando o sistema.');
      return;
    }

    print('\nLogin realizado com sucesso!');
    print('Bem-vindo(a), ${usuarioLogado.nome}!');

    int opcao = -1;

    while (opcao != 0) {
      print('\n========================================');
      print('             PLANO CONTROLE');
      print('========================================');

      print('\n1 - Serviços');
      print('2 - Despesas');
      print('3 - Pagamentos');
      print('4 - Recebimentos');
      print('5 - Documentos');
      print('6 - Relatórios');

      print('\n0 - Sair');
      print('========================================');

      stdout.write('Escolha uma opção: ');
      opcao = int.tryParse(stdin.readLineSync() ?? '') ?? -1;

      try {
        switch (opcao) {
          case 1:
            await menuServicos(servicoRepository);
            break;
          case 2:
            await menuDespesas(despesaRepository, usuarioLogado);
            break;
          case 3:
            await menuPagamentos(pagamentoRepository, documentoService);
            break;
          case 4:
            await menuRecebimentos(recebimentoRepository, documentoService);
            break;
          case 5:
            await menuDocumentos(documentoRepository);
            break;
          case 6:
            await menuRelatorios(relatorioRepository);
            break;
          case 0:
            print('\nEncerrando o Plano Controle...');
            break;
          default:
            print('\nOpção inválida. Escolha uma opção do menu.');
        }
      } catch (erro) {
        print('\nErro ao executar a opção: $erro');
      }
    }
  } finally {
    await conexao.close();
  }
}
