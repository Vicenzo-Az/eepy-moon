/// Tipos de bloco do texto da política (um Markdown mínimo).
enum PolicyBlockKind { title, heading, paragraph, bullet }

class PolicyBlock {
  const PolicyBlock(this.kind, this.text);

  final PolicyBlockKind kind;
  final String text;

  @override
  String toString() => 'PolicyBlock($kind, $text)';
}

/// Converte o arquivo `docs/politica-de-privacidade.md` em blocos para a tela.
///
/// Aceita só o necessário: o cabeçalho `---` (usado pelo GitHub Pages, ignorado
/// aqui), `# título`, `## seção`, `- item` e parágrafos separados por linha em
/// branco. Sem negrito nem links, de propósito: o mesmo arquivo é a página
/// pública e o texto do app.
List<PolicyBlock> parsePolicy(String source) {
  final lines = source.replaceAll('\r\n', '\n').split('\n');
  var i = 0;
  if (lines.isNotEmpty && lines.first.trim() == '---') {
    i = 1;
    while (i < lines.length && lines[i].trim() != '---') {
      i++;
    }
    i++; // fecha o cabeçalho
  }

  final blocks = <PolicyBlock>[];
  final paragraph = <String>[];
  void flush() {
    if (paragraph.isEmpty) return;
    blocks.add(PolicyBlock(PolicyBlockKind.paragraph, paragraph.join(' ')));
    paragraph.clear();
  }

  for (; i < lines.length; i++) {
    final line = lines[i].trimRight();
    if (line.trim().isEmpty) {
      flush();
    } else if (line.startsWith('## ')) {
      flush();
      blocks.add(PolicyBlock(PolicyBlockKind.heading, line.substring(3).trim()));
    } else if (line.startsWith('# ')) {
      flush();
      blocks.add(PolicyBlock(PolicyBlockKind.title, line.substring(2).trim()));
    } else if (line.startsWith('- ')) {
      flush();
      blocks.add(PolicyBlock(PolicyBlockKind.bullet, line.substring(2).trim()));
    } else {
      paragraph.add(line.trim());
    }
  }
  flush();
  return blocks;
}
