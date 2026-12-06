# Analisador sintático descendente recursivo (preditivo) em Elixir
#
# Gramática LL(1) (após remover recursão e fatorar à esquerda):
#
#   S  -> a [ A ] S'
#   S' -> [ A ] S' | λ
#   A  -> B | a [ A ] S'
#   B  -> C B'
#   B' -> : C | λ
#   C  -> c | λ
#
# Cada não terminal é uma função. A produção é escolhida com UM símbolo de
# lookahead, conforme as células da tabela LL da questão 3.
#
# Cada função recebe a lista de tokens restante e devolve {:ok, restante}
# ou {:error, mensagem}. O terceiro argumento acumula o log de produções.

defmodule Analisador do
  # ---------- utilitários ----------
  defp look([t | _]), do: t
  defp look([]), do: "$"

  defp registra(log, nt, prod, toks),
    do: [{nt, prod, Enum.join(toks)} | log]

  # match(t): consome o terminal esperado ou gera erro
  defp casar([esperado | resto], esperado, log), do: {:ok, resto, log}

  defp casar(toks, esperado, _log),
    do: {:error, "esperado #{inspect(esperado)}, encontrado #{inspect(look(toks))}", toks}

  defp erro(nt, toks),
    do: {:error, "símbolo #{inspect(look(toks))} não é esperado em #{nt} (célula vazia da tabela LL)", toks}

  # Encadeia passos; interrompe no primeiro erro
  defp seq({:ok, toks, log}, f), do: f.(toks, log)
  defp seq(erro, _f), do: erro

  # ---------- S ----------
  # M[S,a] = S -> a [ A ] S'
  def s(["a" | _] = toks, log) do
    log = registra(log, "S ", "a [ A ] S'", toks)

    {:ok, toks, log}
    |> seq(&casar(&1, "a", &2))
    |> seq(&casar(&1, "[", &2))
    |> seq(&a(&1, &2))
    |> seq(&casar(&1, "]", &2))
    |> seq(&s_(&1, &2))
  end

  def s(toks, _log), do: erro("S", toks)

  # ---------- S' ----------
  # M[S',[] = S' -> [ A ] S'
  def s_(["[" | _] = toks, log) do
    log = registra(log, "S'", "[ A ] S'", toks)

    {:ok, toks, log}
    |> seq(&casar(&1, "[", &2))
    |> seq(&a(&1, &2))
    |> seq(&casar(&1, "]", &2))
    |> seq(&s_(&1, &2))
  end

  # M[S',]] = M[S',$] = S' -> λ
  def s_(toks, log) do
    if look(toks) in ["]", "$"],
      do: {:ok, toks, registra(log, "S'", "λ", toks)},
      else: erro("S'", toks)
  end

  # ---------- A ----------
  # M[A,a] = A -> a [ A ] S'
  def a(["a" | _] = toks, log) do
    log = registra(log, "A ", "a [ A ] S'", toks)

    {:ok, toks, log}
    |> seq(&casar(&1, "a", &2))
    |> seq(&casar(&1, "[", &2))
    |> seq(&a(&1, &2))
    |> seq(&casar(&1, "]", &2))
    |> seq(&s_(&1, &2))
  end

  # M[A,c] = M[A,:] = M[A,]] = A -> B
  def a(toks, log) do
    if look(toks) in ["c", ":", "]"],
      do: b(toks, registra(log, "A ", "B", toks)),
      else: erro("A", toks)
  end

  # ---------- B ----------
  # M[B,c] = M[B,:] = M[B,]] = B -> C B'
  def b(toks, log) do
    if look(toks) in ["c", ":", "]"] do
      {:ok, toks, registra(log, "B ", "C B'", toks)}
      |> seq(&c(&1, &2))
      |> seq(&b_(&1, &2))
    else
      erro("B", toks)
    end
  end

  # ---------- B' ----------
  # M[B',:] = B' -> : C
  def b_([":" | _] = toks, log) do
    {:ok, toks, registra(log, "B'", ": C", toks)}
    |> seq(&casar(&1, ":", &2))
    |> seq(&c(&1, &2))
  end

  # M[B',]] = B' -> λ
  def b_(["]" | _] = toks, log), do: {:ok, toks, registra(log, "B'", "λ", toks)}
  def b_(toks, _log), do: erro("B'", toks)

  # ---------- C ----------
  # M[C,c] = C -> c
  def c(["c" | _] = toks, log), do: casar(toks, "c", registra(log, "C ", "c", toks))

  # M[C,:] = M[C,]] = C -> λ
  def c([t | _] = toks, log) when t in [":", "]"],
    do: {:ok, toks, registra(log, "C ", "λ", toks)}

  def c(toks, _log), do: erro("C", toks)

  # ---------- ponto de entrada ----------
  def reconhecer(entrada) do
    toks = entrada |> String.replace(~r/\s+/, "") |> String.graphemes()
    total = length(toks)

    resultado =
      case s(toks, []) do
        {:ok, [], log} -> {:ok, log}
        # sobrou entrada: esperava "$"
        {:ok, resto, log} -> {:error, "esperado \"$\", encontrado #{inspect(look(resto))}", resto, log}
        {:error, msg, resto} -> {:error, msg, resto, []}
      end

    IO.puts("\nEntrada: #{entrada}")

    case resultado do
      {:ok, log} ->
        imprime(log)
        IO.puts("Resultado: ACEITA")
        true

      {:error, msg, resto, log} ->
        imprime(log)
        pos = total - length(resto) + 1
        IO.puts("Resultado: REJEITADA - Erro na posição #{pos}: #{msg}")
        false
    end
  end

  defp imprime(log) do
    log
    |> Enum.reverse()
    |> Enum.each(fn {nt, prod, rest} ->
      IO.puts("   restante=#{String.pad_trailing(rest <> "$", 14)} #{nt} -> #{prod}")
    end)
  end
end

Analisador.reconhecer("a[c:c][c:c]")   # aceita
Analisador.reconhecer("a[c:c:c]")      # erro no 6º caractere
