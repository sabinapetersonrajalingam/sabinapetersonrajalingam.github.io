
library(shiny)
library(tidyverse)

uk_weather <- readr::read_csv(
  "https://raw.githubusercontent.com/rfordatascience/tidytuesday/main/data/2025/2025-10-21/historic_station_met.csv"
)

ui <- fluidPage(
  titlePanel("Temperature vs Rainfall"),
  p("The Shiny App explores the relationship between maximum temperature and rainfall
    at UK weather stations, using historic Met Office data from TidyTuesday.
    Select a month and a station below. Each point represents that month in one year. 
    The dataset can be found in the UK Weather section on my website."),
  hr(),  # horizontal line to separate the description from the app
  sidebarLayout(
    sidebarPanel(
      selectInput("month", "Select Month", choices = setNames(1:12, month.name)),
      selectInput("station", "Select Station",
                  choices = uk_weather |> distinct(station) |> arrange(station) |> pull(station))
    ),
    mainPanel(plotOutput("plot"))
  )
)

server <- function(input, output) {
  output$plot <- renderPlot({
    uk_weather |>
      filter(month == as.integer(input$month), station == input$station) |>
      ggplot(aes(x = tmax, y = rain)) +
      geom_point(color = "navy") +
      labs(
        x = "Maximum Temperature (°C)",
        y = "Rainfall (mm)",
        title = str_c("Maximum Temperature vs Rainfall: ", input$station,
                      " in ", month.name[as.integer(input$month)])
      )
  })
}

shinyApp(ui = ui, server = server)
