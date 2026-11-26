class PermissaoService {
  bool podeGerenciarUsuarios(String tipoAcesso) {
    return tipoAcesso == 'Administração';
  }

  bool podeCadastrarDespesa(String tipoAcesso) {
    return tipoAcesso == 'Administração' || tipoAcesso == 'Despesas';
  }

  bool podeRegistrarPagamento(String tipoAcesso) {
    return tipoAcesso == 'Administração' || tipoAcesso == 'Financeiro';
  }

  bool podeConsultarRelatorios(String tipoAcesso) {
    return tipoAcesso == 'Administração' ||
        tipoAcesso == 'Despesas' ||
        tipoAcesso == 'Financeiro';
  }

  bool podeConsultarPagamentos(String tipoAcesso) {
    return tipoAcesso == 'Administração' || tipoAcesso == 'Financeiro';
  }

  bool podeConsultarDocumentos(String tipoAcesso) {
    return tipoAcesso == 'Administração' ||
        tipoAcesso == 'Despesas' ||
        tipoAcesso == 'Financeiro';
  }

  bool podeConsultarServicos(String tipoAcesso) {
    return tipoAcesso == 'Administração' ||
        tipoAcesso == 'Despesas' ||
        tipoAcesso == 'Financeiro';
  }
}
