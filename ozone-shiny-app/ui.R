library(shiny)

shinyUI(fluidPage(
  titlePanel("New York Ozone Level Predictor"),
  
  sidebarLayout(
    sidebarPanel(
      h4("Environmental Parameters"),
      p("Adjust the sliders below to predict daily ozone concentration:"),
      
      sliderInput(
        inputId = "solar",
        label = "Solar Radiation (Langleys):",
        min = 10,
        max = 330,
        value = 185
      ),
      
      sliderInput(
        inputId = "wind",
        label = "Wind Speed (mph):",
        min = 2,
        max = 21,
        value = 10,
        step = 0.5
      ),
      
      sliderInput(
        inputId = "temp",
        label = "Max Daily Temperature (°F):",
        min = 56,
        max = 97,
        value = 78
      ),
      
      hr(),
      h4("Chart Options"),
      
      radioButtons(
        inputId = "xvar",
        label = "Select X-Axis Variable for Plot:",
        choices = c(
          "Temperature (°F)" = "Temp",
          "Wind Speed (mph)" = "Wind",
          "Solar Radiation (Langleys)" = "Solar.R"
        ),
        selected = "Temp"
      ),
      
      checkboxInput(
        inputId = "show_trend",
        label = "Show Linear Trend Line",
        value = TRUE
      )
    ),
    
    mainPanel(
      tabsetPanel(
        type = "tabs",
        
        tabPanel(
          "Prediction & Explorer",
          br(),
          wellPanel(
            h3("Predicted Ozone Concentration"),
            verbatimTextOutput("pred_text"),
            textOutput("category_text")
          ),
          plotOutput("ozone_plot", height = "400px")
        ),
        
        tabPanel(
          "Documentation",
          br(),
          h3("How to Use This Application"),
          p("This Shiny application predicts ground-level ozone concentration (in parts per billion, ppb) using a multiple linear regression model trained on R's built-in ", code("airquality"), " dataset (1973 New York air quality measurements)."),
          
          h4("Step-by-Step Guide"),
          tags$ol(
            tags$li(tags$strong("Adjust Input Sliders:"), " Use the three sliders on the left sidebar to set Solar Radiation, Wind Speed, and Maximum Daily Temperature."),
            tags$li(tags$strong("Read the Prediction:"), " The server automatically recalculates the expected Ozone level along with its 95% prediction interval and air quality status."),
            tags$li(tags$strong("Explore the Chart:"), " Switch the X-axis variable using the radio buttons or toggle the linear trend line with the checkbox. The red diamond marks your custom input scenario against historical observations.")
          ),
          
          h4("Source Code"),
          p("The complete ", code("ui.R"), " and ", code("server.R"), " files are available in the GitHub repository linked in the accompanying pitch presentation.")
        )
      )
    )
  )
))