-- https://writewithharper.com/docs/integrations/language-server#Configuration
return {
  settings = {
    ["harper-ls"] = {
      linters = {
        -- https://writewithharper.com/docs/rules
        SpellCheck = true,
        SpelledNumbers = false,
        AnA = true,
        SentenceCapitalization = true,
        UnclosedQuotes = true,
        WrongApostrophe = false,
        LongSentences = true,
        RepeatedWords = true,
        Spaces = true,
        CorrectNumberSuffix = true,
        Dashes = false,
      },
      markdown = {
        IgnoreLinkTitle = true,
      },
      diagnosticSeverity = "hint",
      isolateEnglish = false,
    },
  },
}
