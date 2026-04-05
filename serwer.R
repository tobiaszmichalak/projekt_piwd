source("utils.r")

serwer <- function(input, output, session) {
  
    dataInput <- reactive({
    req(input$update_data)  
    isolate({
      try({
        data_type <- input$data_type
        date_range <- seq(from = as.Date(input$date_range[1]), to = as.Date(input$date_range[2]), by = "1 day")
        
        data_list <- switch(
          data_type,
          "ceny" = lapply(as.character(date_range), get_CENY_ROZL),
          "pv" = lapply(as.character(date_range), get_HIS_WLK_CAL),
          "wiatr" = lapply(as.character(date_range), get_HIS_WLK_CAL),
          "magazyny" = lapply(as.character(date_range), get_HIS_WLK_CAL),
          "zapotrzebowanie" = lapply(as.character(date_range), get_HIS_WLK_CAL)
        )
        
        data <- rbindlist(data_list, fill = TRUE)
        
        print("Raw data preview:")
        print(head(data))
        
        if (data_type == "ceny") {
          colnames(data) <- c("timestamp", "value")
        } else {
          colnames(data) <- c("timestamp", "zapotrzebowanie", "pv", "wiatr", "magazyny")
          data <- data[, .(timestamp, value = get(data_type))]
        }
        
        data$timestamp <- as.POSIXct(data$timestamp, format = "%Y-%m-%d %H:%M:%S", tz = "GMT")
        
        print("Processed data preview:")
        print(head(data))
        
        return(data)
      }, silent = FALSE)
    })
  })
  
  output$data_table <- renderDT({
    data <- dataInput()
    validate(need(nrow(data) > 0, "No data available for the selected options."))
    datatable(data, options = list(scrollX = TRUE, pageLength = 10))
  })
  
  output$time_series_plot <- renderPlotly({
    data <- dataInput()
    validate(need(nrow(data) > 0, "No data available for the time series plot."))
    
    gg <- ggplot(data, aes(x = timestamp, y = value)) +
      geom_line(color = "blue", size = 1) +
      labs(x = "Czas", y = "Wartość", title = "Szereg Czasowy") +
      theme_minimal()
    
    ggplotly(gg)
  })
  
  output$histogram_plot <- renderPlotly({
    data <- dataInput()
    validate(need(nrow(data) > 0, "No data available for the histogram."))
    
    gg <- ggplot(data, aes(x = value)) +
      geom_histogram(fill = "blue", bins = 20) +
      labs(x = "Wartość", y = "Liczba", title = "Histogram") +
      theme_minimal()
    
    ggplotly(gg)
  })
  
  output$write_data <- downloadHandler(
    filename = function() { "ceny_energii.csv" },
    content = function(file) {
      write.table(dataInput(), file, sep = ";", dec = ",", row.names = FALSE)
    }
  )
}

shinyApp(ui = ui, server = serwer)
