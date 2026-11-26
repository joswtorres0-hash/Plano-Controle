# Anotações para o relatório — Plano Controle

## Etapa 1 — Aplicação de abstração, herança e polimorfismo

### Situação identificada antes da alteração
- O projeto já estava organizado em `models`, `repositories` e `services`.
- Já existiam classes para os dados do sistema, incluindo `Documento`, e um `DocumentoService` responsável por gerar PDFs.
- O serviço já gerava dois tipos de documentos: recibo de recebimento e comprovante de pagamento.
- Apesar de compartilharem o mesmo layout de PDF, as diferenças entre os documentos estavam definidas diretamente por textos e condições dentro do serviço.
- No levantamento do código, não foram encontradas declarações de classes abstratas, herança (`extends`) ou sobrescrita (`@override`).

### Alteração realizada
- Criado `lib/models/documento_financeiro.dart`.
- Criada a classe abstrata `DocumentoFinanceiro`, que define as características que todo documento financeiro deve fornecer.
- Criada a classe `ReciboRecebimento`, que herda de `DocumentoFinanceiro` e define os textos próprios do recibo.
- Criada a classe `ComprovantePagamento`, que herda de `DocumentoFinanceiro` e define os textos próprios do comprovante.
- As subclasses sobrescrevem os getters abstratos usando `@override`.
- Atualizado `lib/services/documento_service.dart` para receber a abstração `DocumentoFinanceiro` no método privado que monta o PDF. Assim, o mesmo método gera documentos diferentes conforme o objeto recebido.
- Mantidas as consultas SQL, a gravação dos documentos no banco, os caminhos dos arquivos e os métodos públicos de geração e regeneração.
- Não foi alterado o esquema do MySQL.

### Conceitos de POO demonstrados
- **Abstração:** `DocumentoFinanceiro` representa as características comuns dos documentos sem ser instanciada diretamente.
- **Herança:** `ReciboRecebimento` e `ComprovantePagamento` herdam da classe abstrata.
- **Polimorfismo:** o método de geração do PDF trabalha com o tipo abstrato `DocumentoFinanceiro`, mas utiliza os valores específicos fornecidos por cada objeto concreto.
- **Sobrescrita:** as subclasses implementam os getters definidos pela classe abstrata usando `@override`.

### Arquivos envolvidos
- Novo: `lib/models/documento_financeiro.dart`.
- Alterado: `lib/services/documento_service.dart`.
- Novo: `test/teste_documento_financeiro.dart`.

### Validação
- Criado teste unitário para conferir os dados específicos de cada tipo de documento.
- A execução de `dart format`, `dart analyze` e `dart test` ainda precisa ser realizada no computador com o Dart instalado e as dependências do projeto disponíveis.
- A geração real dos dois PDFs e a persistência dos registros no MySQL também precisam ser testadas no ambiente do projeto.

### Justificativa da decisão
A geração de recibos e comprovantes já era uma funcionalidade existente e os dois documentos compartilham uma estrutura. A abstração evita manter as diferenças de cada documento espalhadas em condições no serviço e permite adicionar outros tipos de documento no futuro sem reescrever toda a montagem do PDF.

## Pendências para as próximas etapas
- Executar formatação, análise estática e testes automatizados.
- Testar a geração de um recibo e de um comprovante com registros reais do banco.
- Avaliar melhorias de encapsulamento nos modelos, sem quebrar os repositórios e serviços existentes.
- Registrar cada nova alteração, decisão, teste, resultado e pendência nesta seção.
