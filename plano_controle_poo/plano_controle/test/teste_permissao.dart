import 'package:plano_controle/services/permissao_service.dart';

void main() {
  final permissao = PermissaoService();

  print('--- ADMINISTRAÇÃO ---');
  print(
    'Gerenciar usuários: ${permissao.podeGerenciarUsuarios("Administração")}',
  );
  print(
    'Cadastrar despesas: ${permissao.podeCadastrarDespesa("Administração")}',
  );
  print(
    'Registrar pagamentos: ${permissao.podeRegistrarPagamento("Administração")}',
  );

  print('\n--- DESPESAS ---');
  print('Cadastrar despesas: ${permissao.podeCadastrarDespesa("Despesas")}');
  print(
    'Registrar pagamentos: ${permissao.podeRegistrarPagamento("Despesas")}',
  );

  print('\n--- FINANCEIRO ---');
  print('Cadastrar despesas: ${permissao.podeCadastrarDespesa("Financeiro")}');
  print(
    'Registrar pagamentos: ${permissao.podeRegistrarPagamento("Financeiro")}',
  );

  print('\n--- TESTE ---');
  print('Gerenciar usuários: ${permissao.podeGerenciarUsuarios("Teste")}');
}
