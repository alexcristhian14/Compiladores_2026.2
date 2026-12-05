# Reconhecimento de Autores com Expressões Regulares

Programa desenvolvido como parte da **Lista de Exercícios da 2ª Unidade** da disciplina de **Compiladores e Paradigmas de Programação**, abordando conceitos de **Análise Léxica** e reconhecimento de padrões por meio de expressões regulares.

## Tecnologias
- Elixir
- Biblioteca nativa `Regex`

## Funcionalidades

O programa verifica se nomes de autores atendem ao padrão definido na expressão regular, considerando:
- Sobrenomes e sufixos;
- Iniciais dos autores;
- Infixos;
- Listas de autores;
- Expressão `et al.`.

São realizados testes com **4 exemplos válidos e 4 inválidos**, apresentando os resultados como `ACEITO` ou `REJEITADO`.

## Como executar

**1.** Certifique-se de que o Elixir esteja instalado.

Verifique a instalação:

```bash
elixir --version
```

**2.** Execute o programa na pasta do projeto:

```bash
elixir analisador.exs
```

## Objetivo

Aplicar expressões regulares na identificação de padrões léxicos, utilizando Elixir para verificar se determinadas cadeias pertencem à linguagem definida na atividade.

---

**Disciplina:** Compiladores e Paradigmas de Programação  
**Atividade:** Lista de Exercícios (2ª Unidade)  
**Linguagem:** Elixir