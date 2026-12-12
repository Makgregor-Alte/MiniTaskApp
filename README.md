# Mini Task App

Aplicativo mobile para gerenciamento de tarefas e
hábitos pessoais, desenvolvido utilizando Dart e Flutter.

## Contexto acadêmico

- Instituição: SENAI
- Unidade curricular: Codificação de Aplicativos Mobile com Flutter
- Atividade Avaliativa de Entrega 02
- Autor: Makgregor Alves Altê

## Funcionalidades

- Cadastro de novas tarefas.
- Listagem dinâmica e rolável.
- Marcação de tarefas concluídas e pendentes.
- Filtragem por status de conclusão.
- Exclusão de tarefas concluídas mediante confirmação.
- Indicador de progresso.
- Contadores dinâmicos.
- Validação de campos vazios.
- Navegação entre telas.

## Tecnologias

- Dart
- Flutter
- Material Design 3

## Implementação

A aplicação utiliza programação orientada a objetos,
StatefulWidget e setState() para gerenciamento de estado.

A interface utiliza ListView.builder, CheckboxListTile,
FloatingActionButton, TextField, TextEditingController
e Navigator.

Todo o código-fonte está concentrado no arquivo main.dart,
sem dependências externas.

Os dados são armazenados exclusivamente em memória,
conforme os requisitos da atividade avaliativa.

## Como executar

### DartPad

1. Acesse https://dartpad.dev/
2. Crie um projeto Flutter.
3. Copie o conteúdo do arquivo main.dart.
4. Cole no editor e pressione Run.

### Flutter SDK

Crie um projeto Flutter padrão, substitua o arquivo
lib/main.dart pelo main.dart deste repositório e execute:

    flutter run

## Estrutura

    MiniTaskApp/
    ├── main.dart
    ├── README.md
    └── .gitignore

## Finalidade

Projeto acadêmico desenvolvido para consolidar os
fundamentos de desenvolvimento mobile multiplataforma,
modelagem de dados, interfaces reativas e gerenciamento
de estado utilizando Flutter.
