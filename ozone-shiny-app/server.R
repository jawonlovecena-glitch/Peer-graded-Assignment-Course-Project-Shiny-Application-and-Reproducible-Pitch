library(shiny)

# Clean dataset and fit multiple linear regression model once at startup
clean_air <- na.omit(airquality)
ozone_model <- lm(Ozone ~ Solar.R + Wind + Temp, data = clean_air)

shinyServer(function(input, output) {
  
  prediction_data <- reactive({
    newdata <- data.frame(
      Solar.R = input$solar,
      Wind = input$wind,
      Temp = input$temp
    )
    pred <- predict(ozone_model, newdata = newdata, interval = "prediction", level = 0.95)
    # Ozone concentration cannot be physically negative
    pmax(pred, 0)
  })
  
  output$pred_text <- renderText({
    res <- prediction_data()
    sprintf(
      "Estimated Ozone: %.1f ppb  (95%% Prediction Interval: %.1f - %.1f ppb)",
      res[1, "fit"], res[1, "lwr"], res[1, "upr"]
    )
  })
  
  output$category_text <- renderText({
    val <- prediction_data()[1, "fit"]
    status <- if (val < 40) {
      "Air Quality Status: Low / Good"
    } else if (val < 70) {
      "Air Quality Status: Moderate"
    } else {
      "Air Quality Status: Elevated / High"
    }
    status
  })
  
  output$ozone_plot <- renderPlot({
    x_col <- input$xvar
    x_vals <- clean_air[[x_col]]
    y_vals <- clean_air$Ozone
    
    x_labels <- c(
      Temp = "Maximum Daily Temperature (°F)",
      Wind = "Wind Speed (mph)",
      Solar.R = "Solar Radiation (Langleys)"
    )
    
    user_x <- switch(
      x_col,
      Temp = input$temp,
      Wind = input$wind,
      Solar.R = input$solar
    )
    user_y <- prediction_data()[1, "fit"]
    
    plot(
      x_vals, y_vals,
      pch = 19,
      col = rgb(0.12, 0.47, 0.71, 0.65),
      xlab = x_labels[[x_col]],
      ylab = "Ozone Concentration (ppb)",
      main = paste("Historical Ozone vs.", x_labels[[x_col]]),
      ylim = c(0, max(c(y_vals, user_y)) + 15)
    )
    
    if (input$show_trend) {
      abline(lm(y_vals ~ x_vals), col = "#2ca02c", lwd = 2, lty = 2)
    }
    
    points(user_x, user_y, pch = 18, col = "#d62728", cex = 2.4)
    legend(
      "topleft",
      legend = c("Historical Observations", "Your Predicted Scenario"),
      pch = c(19, 18),
      col = c(rgb(0.12, 0.47, 0.71, 0.8), "#d62728"),
      pt.cex = c(1.2, 2.0),
      bty = "n"
    )
  })
})