library(shiny)
library(shinythemes)
library(tidyverse)
library(scales)

# LOAD DATASETS
df_original <- read_csv("Car_Claims.csv", show_col_types=FALSE) %>%
  rename_with(tolower) %>%
  rename(claim_amount = claims) %>%
  select(-id) # Remove ID and the redundant 'age' variable

df <- df_original %>% drop_na() %>% select(-age) %>%
  mutate(across(where(is.character), as.factor),
         across(c(outcome, vehicle_ownership, married, children), as.factor))

# Premium Loading For Past Accidents
get_accident_loading <- function(num_accidents) {
  if (num_accidents == 0) {
    return(1) # no loading for a clean record
  } else if (num_accidents == 1) {
    return(1.1) # loading for 1 accident
  } else if (num_accidents == 2) {
    return(1.1 * 1.05) # loading for 2 accidents
  } else {
    return(1.1 * 1.05 * 1.05) # A further increment for 3+ accidents
  }
}

# DEFINE GLM FORMULAS
formula_freq <- formula(outcome ~ gender + driving_experience + vehicle_ownership + 
                          vehicle_year + married + children + annual_mileage + 
                          speeding_violations)
formula_sev <- formula(claim_amount ~ gender + driving_experience + vehicle_type)

# CREATE GLMS
## Claim Frequency Model
final_model_freq <- glm(formula_freq,
                        family = binomial(link = "logit"), data = df)
## Claim Severity Model
claims_only_df <- df %>% filter(outcome == 1)
final_model_sev <- glm(formula_sev,
                            family = Gamma(link = "log"),
                            data = claims_only_df)

# UI
ui <- fluidPage(
  title="Car Insurance Premium Pricer",
  theme = shinytheme("spacelab"),
  titlePanel(
    div(
      h1("Car Insurance Premium Calculator"),
      h5("Made by: Omar Amin", style = "margin-top: -8px;")
    )
  ),
  br(),
  
  fluidRow(
    column(width = 10, offset = 1,
           wellPanel(
             h3("Policyholder & Vehicle Profile"),
             hr(),
             
             fluidRow(
               column(4,
                      selectInput("gender_in", "Gender:", 
                                  choices = c("female", "male")),
                      selectInput("experience_in", "Driving Experience:", 
                                  choices = c("0-9y", "10-19y", "20-29y", "30y+")),
                      selectInput("year_in", "Vehicle Year:", 
                                  choices = c("before 2015", "after 2015"))
               ),
               
               column(4,
                      radioButtons("married_in", "Married:", 
                                   choices = list("Yes" = 1, "No" = 0), inline = TRUE),
                      radioButtons("children_in", "Children:", 
                                   choices = list("Yes" = 1, "No" = 0), inline = TRUE),
                      radioButtons("ownership_in", "Owns Vehicle:", 
                                   choices = list("Yes" = 1, "No" = 0), inline = TRUE),
                      selectInput("type_in", "Vehicle Type:", 
                                  choices = c("sedan", "sports car"))
               ),
               
               column(4,
                      numericInput("mileage_in", "Annual Mileage:", value = 12000, min = 0, step = 1000),
                      numericInput("speeding_in", "Speeding Violations:", value = 0, min = 0, step = 1),
                      numericInput("accidents_in", "Past Accidents:", value = 0, min = 0, step = 1)
               )
             )
           ),
           
           div(align = "center", 
               actionButton("calculate_btn", "Get Quote", icon = icon("calculator"), class = "btn-primary btn-lg")
           ),
           
           hr(),
           div(align = "center",
               h2("Estimated Pure Premium:"),
               
               uiOutput("premium_display_ui")
           )
    )
  )
)

# SERVER
server <- function(input, output) {
  
  premium_display <- reactiveVal(NULL)
  
  observeEvent(input$calculate_btn, {
  
    # Retrieve input data from user inputs from UI
    newdata <- data.frame(
      gender = factor(input$gender_in, levels = levels(df$gender)),
      driving_experience = factor(input$experience_in, levels = levels(df$driving_experience)),
      vehicle_ownership = factor(input$ownership_in, levels = levels(df$vehicle_ownership)),
      vehicle_year = factor(input$year_in, levels = levels(df$vehicle_year)),
      married = factor(input$married_in, levels = levels(df$married)),
      children = factor(input$children_in, levels = levels(df$children)),
      annual_mileage = input$mileage_in,
      speeding_violations = input$speeding_in,
      past_accidents = input$accidents_in,
      vehicle_type = factor(input$type_in)
    )
    
    # Predict outcome
    pred_outcome = predict(final_model_freq, newdata=newdata,
                           type="response")
    # Predict severity
    pred_sev = predict(final_model_sev,
                           newdata = newdata, type = "response")

    # get accident loading multiplier
    accident_multiplier = get_accident_loading(newdata$past_accidents)
    
    # Calculate pure premium
    pure_premium = pred_outcome * pred_sev * accident_multiplier
    
    # Save and output results
    formatted_premium = dollar(pure_premium, accuracy = 0.01)
    premium_display(formatted_premium)
  })
  
  output$premium_display_ui = renderUI({
    if (is.null(premium_display())) {
      h4("Please enter your details and click 'Get Quote'")
    } else {
      h1(strong(premium_display()))
    }
  })
}

# Run the application 
shinyApp(ui = ui, server = server)
