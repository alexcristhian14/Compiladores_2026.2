# Definição dos elementos da expressão regular
letra = "[A-ZÀÁÂÃÉÊÍÓÔÕÚÜÇ]"

sufixo = "(?:NETO|NETA|JÚNIOR|JUNIOR|FILHO|FILHA|SOBRINHO)"

infixo = "(?:de|da|do|das|dos|e)"
sobrenome = "#{letra}{2,}(?: #{sufixo})*"
inicial = "#{letra}\\."
autor = "#{sobrenome}, #{inicial}(?: (?:#{infixo} )?#{inicial})*(?: #{infixo}\\.)?"

# Expressão regular completa
padrao =
  "\\A(?:#{autor}(?: #{autor})*|#{autor} et al\\.)\\z"

# Compilação da expressão regular
regex = Regex.compile!(padrao, "u")

validos = [
  "MEDEIROS, A. C. L.",
  "ALVES FILHO, J. de S.",
  "LIMA, A. SILVA, B.",
  "OLIVEIRA, P. R. et al."
]

invalidos = [
  "MEDEIROS A. C. L.",
  "ALVES FILHO, J S.",
  "LIMA,A.",
  "OLIVEIRA, P. R. et al"
]

motivo_rejeicao = fn nome ->
  cond do
    not String.contains?(nome, ",") -> "Ausência da vírgula entre o sobrenome e as iniciais."

    not String.contains?(nome, ", ") -> "Ausência de espaço após a vírgula."

    Regex.match?(~r/ et al\z/u, nome) -> "Ausência do ponto final em 'et al.'."

    Regex.match?( ~r/,\s*[A-ZÀÁÂÃÉÊÍÔÕÚÜÇ](?: |$)/u, nome) -> "Ausência de ponto após uma inicial."

    Regex.match?(~r/ [A-ZÀÁÂÃÉÊÍÔÕÚÜÇ]\z/u, nome) -> "A última inicial não possui ponto final."

    true -> "A cadeia não corresponde ao padrão definido pela expressão regular."
  end
end

reconhecer = fn nome ->
  if Regex.match?(regex, nome) do
    IO.puts("#{nome} -> ACEITO\n")
  else
    IO.puts("#{nome} -> REJEITADO")
    IO.puts("Motivo: #{motivo_rejeicao.(nome)}\n")
  end
end

IO.puts("===== CADEIAS VÁLIDAS =====")

Enum.each(validos, reconhecer)

IO.puts("\n===== CADEIAS INVÁLIDAS =====")

Enum.each(invalidos, reconhecer)
