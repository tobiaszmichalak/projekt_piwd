library(shiny)
library(bslib)
library(ggplot2)
library(plotly)
library(DT)

ui <- page_sidebar(
  title = "Ceny Energii",
  theme = bs_theme(preset = "sandstone"),
  
  sidebar = sidebar(
    width = 325,
    card(
      card_header("Wybór danych"),
      helpText("Wybierz typ danych do przeglądania."),
      selectInput(
        inputId = "data_type",
        label = "Typ danych",
        choices = list(
          "Ceny" = "ceny",
          "PV" = "pv",
          "Wiatr" = "wiatr",
          "Magazyny" = "magazyny",
          "Zapotrzebowanie" = "zapotrzebowanie"
        ),
        selected = "ceny"
      )
    ),
    card(
      card_header("Zakres dat"),
      helpText("Wybierz zakres dat (od 2024-06-14 do dziś)."),
      dateRangeInput(
        inputId = "date_range",
        label = "Zakres dat",
        start = as.character(Sys.Date() - 7),
        end = as.character(Sys.Date() - 1),
        min = "2024-06-14",
        max = as.character(Sys.Date() - 1)
      )
    ),
    card(
      card_header("Aktualizacja danych"),
      actionButton("update_data", "Aktualizuj dane")
    )
  ),
  
  card(
    navset_card_pill(
      nav_panel(
        title = "Tabela",
        card_body(DTOutput("data_table"))
      ),
      nav_panel(
        title = "Wykres czasowy",
        card_body(plotlyOutput("time_series_plot"))
      ),
      nav_panel(
        title = "Histogram",
        card_body(plotlyOutput("histogram_plot"))
      )
    )
  )
)
