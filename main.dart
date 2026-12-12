import 'package:flutter/material.dart';

void main() {
  runApp(const MiniTaskApp());
}

// Modelo de uma tarefa: novos itens sempre começam como pendentes.
class Tarefa {
  final String titulo;
  bool concluida;

  Tarefa({required this.titulo, this.concluida = false});
}

class MiniTaskApp extends StatelessWidget {
  const MiniTaskApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Mini Task App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF315D70)),
      ),
      home: const TelaTarefas(),
    );
  }
}

// Opções de visualização da lista, sem alterar os dados armazenados.
enum FiltroTarefas { todas, pendentes, concluidas }

class TelaTarefas extends StatefulWidget {
  const TelaTarefas({super.key});

  @override
  State<TelaTarefas> createState() => _TelaTarefasState();
}

class _TelaTarefasState extends State<TelaTarefas> {
  // Lista tipada em memória. Os dados não são persistidos ao fechar o app.
  final List<Tarefa> _tarefas = [
    Tarefa(titulo: 'Revisar os conteúdos da aula'),
    Tarefa(titulo: 'Praticar programação em Dart'),
    Tarefa(titulo: 'Organizar as tarefas da semana'),
  ];

  FiltroTarefas _filtro = FiltroTarefas.todas;

  Future<void> _limparConcluidas() async {
    // Solicita confirmação antes de remover tarefas da lista em memória.
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (contexto) => AlertDialog(
        title: const Text('Limpar concluídas?'),
        content: const Text(
          'Todas as tarefas concluídas serão removidas. '
          'As pendentes serão mantidas.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(contexto).pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(contexto).pop(true),
            child: const Text('Limpar'),
          ),
        ],
      ),
    );

    if (!mounted || confirmar != true) return;

    final quantidade = _tarefas.where((tarefa) => tarefa.concluida).length;
    setState(() {
      _tarefas.removeWhere((tarefa) => tarefa.concluida);
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('$quantidade tarefa(s) removida(s).')),
    );
  }

  Future<void> _adicionarTarefa() async {
    // A segunda tela devolve o título digitado ou null, se cancelada.
    final titulo = await Navigator.of(context).push<String>(
      MaterialPageRoute<String>(builder: (_) => const TelaNovaTarefa()),
    );

    if (!mounted || titulo == null || titulo.trim().isEmpty) return;

    setState(() {
      _tarefas.add(Tarefa(titulo: titulo.trim()));
      // Garante que a nova tarefa fique visível após o cadastro.
      if (_filtro == FiltroTarefas.concluidas) {
        _filtro = FiltroTarefas.pendentes;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final concluidas = _tarefas.where((tarefa) => tarefa.concluida).length;
    final total = _tarefas.length;
    final pendentes = total - concluidas;
    final progresso = total == 0 ? 0.0 : concluidas / total;
    final cores = Theme.of(context).colorScheme;

    // O filtro altera apenas a visualização, não a lista original.
    final visiveis = _tarefas.where((tarefa) {
      switch (_filtro) {
        case FiltroTarefas.todas:
          return true;
        case FiltroTarefas.pendentes:
          return !tarefa.concluida;
        case FiltroTarefas.concluidas:
          return tarefa.concluida;
      }
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mini Task App'),
        actions: [
          IconButton(
            tooltip: 'Limpar tarefas concluídas',
            onPressed: concluidas == 0 ? null : _limparConcluidas,
            icon: const Icon(Icons.delete_sweep_outlined),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Card(
                color: cores.primaryContainer,
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Meu progresso',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              color: cores.onPrimaryContainer,
                            ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '$concluidas de $total concluídas · $pendentes pendentes',
                        style: TextStyle(color: cores.onPrimaryContainer),
                      ),
                      const SizedBox(height: 12),
                      LinearProgressIndicator(
                        value: progresso,
                        semanticsLabel: 'Progresso das tarefas',
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 4),
              child: Text('Minhas tarefas',
                  style: Theme.of(context).textTheme.titleMedium),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  for (final opcao in FiltroTarefas.values)
                    ChoiceChip(
                      label: Text(switch (opcao) {
                        FiltroTarefas.todas => 'Todas ($total)',
                        FiltroTarefas.pendentes => 'Pendentes ($pendentes)',
                        FiltroTarefas.concluidas => 'Concluídas ($concluidas)',
                      }),
                      selected: _filtro == opcao,
                      onSelected: (_) => setState(() => _filtro = opcao),
                    ),
                ],
              ),
            ),
            // A lista é construída dinamicamente a partir do modelo em memória.
            Expanded(
              child: visiveis.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Text(
                          switch (_filtro) {
                            FiltroTarefas.todas => 'Nenhuma tarefa cadastrada.',
                            FiltroTarefas.pendentes => 'Nenhuma tarefa pendente.',
                            FiltroTarefas.concluidas => 'Nenhuma tarefa concluída.',
                          },
                          textAlign: TextAlign.center,
                        ),
                      ),
                    )
                  : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
                    itemCount: visiveis.length,
                    itemBuilder: (context, index) {
                      final tarefa = visiveis[index];
                      return Card(
                        key: ObjectKey(tarefa),
                        child: CheckboxListTile(
                          value: tarefa.concluida,
                          controlAffinity: ListTileControlAffinity.leading,
                          title: Text(
                            tarefa.titulo,
                            style: TextStyle(
                              decoration: tarefa.concluida
                                  ? TextDecoration.lineThrough
                                  : TextDecoration.none,
                            ),
                          ),
                          subtitle: Text(tarefa.concluida ? 'Concluída' : 'Pendente'),
                          // O setState atualiza o item e os indicadores de progresso.
                          onChanged: (valor) {
                            setState(() {
                              tarefa.concluida = valor ?? false;
                            });
                          },
                        ),
                      );
                    },
                  ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _adicionarTarefa,
        icon: const Icon(Icons.add),
        label: const Text('Nova tarefa'),
      ),
    );
  }
}

class TelaNovaTarefa extends StatefulWidget {
  const TelaNovaTarefa({super.key});

  @override
  State<TelaNovaTarefa> createState() => _TelaNovaTarefaState();
}

class _TelaNovaTarefaState extends State<TelaNovaTarefa> {
  final TextEditingController _controleTitulo = TextEditingController();
  String? _erro;

  void _salvar() {
    final titulo = _controleTitulo.text.trim();

    // Evita o cadastro de tarefas vazias ou formadas apenas por espaços.
    if (titulo.isEmpty) {
      setState(() {
        _erro = 'Informe o título da tarefa.';
      });
      return;
    }

    Navigator.of(context).pop(titulo);
  }

  @override
  void dispose() {
    // Libera o controlador quando a tela de cadastro é encerrada.
    _controleTitulo.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Nova tarefa')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            Text('O que você precisa fazer?',
                style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 8),
            const Text('Escreva uma tarefa ou um hábito que deseja acompanhar.'),
            const SizedBox(height: 24),
            TextField(
              controller: _controleTitulo,
              autofocus: true,
              maxLength: 120,
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.done,
              decoration: InputDecoration(
                labelText: 'Título da tarefa',
                hintText: 'Ex.: estudar Flutter',
                border: const OutlineInputBorder(),
                errorText: _erro,
              ),
              onChanged: (_) {
                if (_erro != null) setState(() => _erro = null);
              },
              onSubmitted: (_) => _salvar(),
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: _salvar,
              icon: const Icon(Icons.check),
              label: const Text('Salvar tarefa'),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancelar'),
            ),
          ],
        ),
      ),
    );
  }
}
