
library(shiny)
library(shinydashboard)
library(ggplot2)
library(dplyr)
library(readr)
library(plotly)
library(DT)
library(survival)

dig.df <- read_csv("../data/dig_cleaned.csv")    #dig.df data filtered to only the 17 variables from assignment 4
glimpse(dig.df)

codebook <- read_csv("../data/cleaned_codebook.csv")
glimpse(codebook)

ui <- dashboardPage(
  skin = "purple",
  
  dashboardHeader(title = "Data Exploration of Digitalis Investigation Group (DIG) Trial",
                  titleWidth = 600), #made the width wider so it could be fully displayed
  
  dashboardSidebar(
    sidebarMenu(
      menuItem("General Overview", tabName = "overview", icon = icon("dashboard")),
      menuItem("DIG Data Table and Codebook", tabName = "table", icon = icon("table")),
      menuItem("Baseline Characteristics", tabName = "baseline", icon = icon("users")),
      menuItem("Clinical Outcomes", tabName = "outcome", icon = icon("chart-line")),
      menuItem("Survival Analysis", tabName = "survival", icon = icon("heartbeat")),
      menuItem("Relationships of Variables", tabName = "variables", icon = icon("braille"))
    )
  ),
  
  dashboardBody(
    tabItems(
      tabItem(tabName = "overview",
              h2("General Overview"),
              fluidRow(
                box(
                    title = "About the DIG Trial",
                    status = "info",   #this makes the title light blue. discovered this during the datacamp course on shinydashboard
                    width = 12,
                    solidHeader = TRUE,
                    p("The DIG (Digitalis Investigation Group) Trial was a randomized, double-blind, multicenter trial with more than 300 centers in the United States and Canada participating."),
                    p("The purpose of the trial was to examine the safety and efficacy of Digoxin in treating patients with congestive heart failure in sinus rhythm."),
                    p("Digitalis was introduced clinically more than 200 years ago and has since become a commonly prescribed medication for the treatment of heart failure; however, there was considerable uncertainty surrounding its safety and efficacy.")
              )),
              fluidRow(
                column(
                  width = 6,
                box(
                    title = "About this Data Exploration",
                    status = "info",
                    width = 12,
                    solidHeader = TRUE,
                    p("This interactive application is for the exploration of the DIG trial dataset. It investigates the baseline characteristics, clinical outcomes, survival analysis and relationships between variables"),
                    p("The contents of the different sections can be viewed and analysed by selecting the items on the sidebar"),
                    p("The variables used were ID, TRTMT, AGE, SEX, BMI, KLEVEL, CREAT, DIABP, SYSBP, HYPERTEN, CVD, WHF, DIG, HOSP, HOSPDAYS, DEATH and DEATHDAY. These can be viewed in the DIG data table section and the codebook is illustrated with only these variables.")
                ),
                fluidRow(    #used valueBoxOutput 4 times to illustrate the different percentages
                  box(
                    title = "Placebo",
                    status = "info",
                    width = 12,
                    solidHeader = TRUE,
                    valueBoxOutput("male_p"),
                    valueBoxOutput("female_p")),
                  box(
                    title = "Treatment",
                    status = "info",
                    width = 12,
                    solidHeader = TRUE,
                    valueBoxOutput("male_t"),
                    valueBoxOutput("female_t")
                  ))),
                column(
                  width = 6,
                box(
                    title = "Distribution of Treatment Groups",
                    status = "info",
                    width = 12,
                    solidHeader = TRUE,
                    height = "650px",
                    plotlyOutput("treatment_groups", height = "500px")
                )))),
      tabItem(tabName = "table",
              h2("DIG Data Table"),
              dataTableOutput("dig_table"),
              h2("DIG Codebook"),
              dataTableOutput("codebook_table")),
      tabItem(tabName = "baseline",
              h2("Baseline Characteristics"),
        fluidRow(              #using fluidRow() and column() to align layout of boxes and graphs
          column(
            width = 4,
          box(
            title = "Characteristics of Interest",
            status = "info",
            solidHeader = TRUE,
            width = 12,
            p("Baseline characteristics include continuous variables, such as Age or BMI, as well as categorical variables, such as Sex."),
            p("Understanding the study populaton starts with comparing groups at a baseline level."),
            p("Observing the distribution of baseline characteristcs between Treatment and Placebo groups determine the presence of any unusual patterns or inconsistencies that would affect the results of the trial."),
            p("For a randomised trial, we expect to see a reasonably even distribution of baseline character among both groups")
        ),
          box(
            title = "Explore Baseline Characteristics",
            status = "info",
            solidHeader = TRUE,
            width = 12,
        selectInput(               #allow user to select one of the below characteristics as input for the output graph.
            "baseline",
            "Select Characteristic",
            choices = c("AGE" = "AGE", "SEX" = "SEX", "BMI" = "BMI", "Potassium Level" = "KLEVEL", "Creatinine Level" = "CREAT", "Diastolic Blood Pressure" = "DIABP", "Systolic Blood Pressure" = "SYSBP", "Hypertension" = "HYPERTEN", "Cardiovascular Disease" = "CVD"), 
            selected = "AGE"   #pre-selected age variable untill user changes
          ))),
        column(
          width =8,
          box(
          width = 12,
          title = "Baseline Characteristics Distribution",
          status = "info",
          solidHeader = TRUE,
        plotlyOutput("baseline_plot", height = "500px")
        )))),
      tabItem(tabName = "outcome",
              h2("Clinical Outcomes"),
              fluidRow(
                column(
                  width=4,
                box(
                  title = "Clinical Outcomes among Treatment Groups",
                  status = "info",
                  solidHeader = TRUE,
                  width = 12,
                  selectInput(
                    "variable1",
                    "Select Clinical Outcome",
                    choices = c("Vital Status (DEATH)"= "DEATH", "Hospitalisation (HOSP)" = "HOSP"),
                    selected = "DEATH"),
                  selectInput(
                    "variable2",
                    "Select Variable of Interest",
                    choices = c("Cardiovascular Disease" = "CVD", "Worsening Heart Failure" = "WHF", "Digoxin Toxicity" = "DIG"),
                    selected = "CVD"
                  )    # utilise two select inputs for the output plot. 
                ),
                box(
                  title = "Clinical Outcome vs Medical History",
                  status = "info",
                  solidHeader = TRUE,
                  width = 12,
                  p("Patient information includes two clinical outcomes, their vital status and whether they have been hospitalised or not."),
                  p("History of multiple medical conditions, cardiovascular disease, worsening heart failure and digoxin toxicity, is also available for each patient."),
                  p("Comparing a clinical outcome with a medical condition among the treatment groups provides insight to the study population. ")
                )),
             
                  box(
                    title = "Clinical Outcomes among Treatment Groups",
                    status = "info",
                    solidHeader = TRUE,
                    width = 8,
              plotlyOutput("clinical_barchart", height = "500px")
                
              ))),
      tabItem(tabName = "survival",
              h2("Survival Analysis"),
              fluidRow(
                column(
                  width = 4,
                  box(
                    status = "info",
                    solidHeader = TRUE,
                    width = 12,
                    p("The dataset provides time-to-event information, where event = death (or last follow-up). This tracks both when and if this event occurs."),
                    p("Plotting survival probabilities of the study population and comparing the treatment groups is vital. This establishes any patterns or association between the event and the treatment administered."),
                    p("Including medical history is beneficial as a medical condition may have an adverse effect on time-to-event.")
                  ),
                  box(
                    title = "Medical History",
                    status = "info",
                    solidHeader = TRUE,
                    width = 12,
                    selectInput(    # user must select medical condition to compare
                      "variable3",
                      "Select Variable of Interest",
                      choices = c("Cardiovascular Disease" = "CVD", "Worsening Heart Failure" = "WHF", "Digoxin Toxicity" = "DIG"),
                      selected = "CVD"
                    )
                  ),
                  box(
                    title = "Age Range",
                    status = "info",
                    solidHeader = TRUE,
                    width = 12,
                      sliderInput(     #slider used to filter input based on age range of patients. 
                        "slider1",
                        "Set Age Range",
                        min=0,
                        max = 100,
                        value = c(0,100)  #gave from 0 to 100 to account for all ages, then user can filter as they wish.
                      ))),    
                    box(
                    title = ("Kaplan-Meier Plot:Mortality Among Treatment Groups, stratified by Medical Condition"),
                    status = "info",
                    solidHeader = TRUE,
                    width = 7,
                    plotlyOutput("surv_KMplot", height = "500px")
                    )
              )),
      tabItem(tabName = "variables",
              h2("Relationships of Variables"),
              fluidRow(
                column(  #using column to split the dashboard. width = 4 takes up 1/3 of the page
                  width = 4,
                box(
                  title = "What variables are being compared?",
                  status = "info",
                  width = 12, #width = 12 here fills the entire column (width = 4 of the whole page)
                  solidHeader = TRUE,
                  p("This section investigates whether there is a linear relationship between systolic and diastolic blood pressures. It also highlights if treatment group or hypertension status affects this relationship.")
                ),
                  box(
                    title = "Adjust Systolic Blood Pressure",
                    status = "info",
                    width = 12,
                    solidHeader = TRUE,   #created 2 slider inputs to change the systolic and diastolic blood pressure measures for all 3 graphs simultaneously
                    sliderInput(inputId = "sbp", 
                                label = "Select Systolic Blood Pressure Range (mmHg):", 
                                min = min(dig.df$SYSBP, na.rm = TRUE),
                                max = max(dig.df$SYSBP, na.rm = TRUE), 
                                value = range(dig.df$SYSBP, na.rm = TRUE)  #this displays the full range of values as default
                    )),
                  box(
                    title = "Adjust Diastolic Blood Pressure",
                    status = "info",
                    width = 12,
                    solidHeader = TRUE,
                    sliderInput(inputId = "dbp", 
                                label = "Select Diastolic Blood Pressure Range (mmHg):", 
                                min = min(dig.df$DIABP, na.rm = TRUE),
                                max = max(dig.df$DIABP, na.rm = TRUE), 
                                value = range(dig.df$DIABP, na.rm = TRUE)
                  ))),
                column(
                  width = 8, #this takes up 2/3 of the dashboard page
                box(
                  title = "Systolic v Diastolic Blood Pressures",
                  status = "info",
                  width = 12,
                  solidHeader = TRUE,
                  checkboxInput(inputId = "line", label = "Show Regression Line", value = TRUE),
                  plotlyOutput("sys_v_dia", height = "350px")
                ))),
                fluidRow(
                box(
                  title = "Does treatment group affect this relationship?",
                  status = "info",
                  width = 6,
                  solidHeader = TRUE,
                  radioButtons(inputId = "treatment_group", label = "Select Treatment Group:", choices = c("Treatment", "Placebo", "Both"), selected = "Both"),
                  plotlyOutput("treatment_relationship", height = "375px"),
                  dataTableOutput("treatment_table", width = "100%")
                ),
                box(
                  title = "Does hypertension history affect this relationship?",
                  status = "info",
                  width = 6,
                  solidHeader = TRUE,
                  radioButtons(inputId = "hypertension_group", label = "Select Hypertension History Group:", choices = c("Yes", "No", "NA", "All"), selected = "All"),
                  plotlyOutput("hypertension_relationship", height ="350px"),
                  dataTableOutput("hypertension_table", width = "100%")
                ))
              ))
    ))
  


server <- function(input, output) { 
  output$male_p <- renderValueBox({
    valueBox(
      value = round(mean(
      dig.df$SEX[dig.df$TRTMT == "Placebo"] == "Male", na.rm = TRUE) * 100, 2),
    subtitle = "Male (%)",
    icon = icon("mars"), #gender symbol for male
    color = "light-blue"
    )
  })
  
  output$female_p <- renderValueBox({
    valueBox(
      value = round(mean(
        dig.df$SEX[dig.df$TRTMT == "Placebo"] == "Female", na.rm = TRUE) * 100, 2),
      subtitle = "Female (%)",
      icon = icon("venus"), #gender symbol for female
      color = "purple"
      )
  })
  
  output$male_t <- renderValueBox({
    valueBox(
      value = round(mean(
        dig.df$SEX[dig.df$TRTMT == "Treatment"] == "Male", na.rm = TRUE) * 100, 2),
      subtitle = "Male (%)",
      icon = icon("mars"),
      color = "light-blue" #using light-blue as lightblue is not recognised for valueBox
    )
  })
  
  output$female_t <- renderValueBox({
    valueBox(
      value = round(mean(
        dig.df$SEX[dig.df$TRTMT == "Treatment"] == "Female", na.rm = TRUE) * 100, 2),
      subtitle = "Female (%)",
      icon = icon("venus"),
      color = "purple"
    )
  })
  
  output$treatment_groups <- renderPlotly({
    ggplot(data = dig.df, 
           mapping = aes(x = TRTMT, y = 100*(after_stat(count))/sum(after_stat(count)), fill = TRTMT,
                         label1 = TRTMT,
                         label2 = after_stat(count)
                         )) + 
      geom_bar(alpha = 0.5) +
      geom_text(aes(label = round(after_stat(count)/sum(after_stat(count))*100, 2)), stat = "count", position = position_stack(vjust = 0.5)) +
      scale_fill_manual(values = c("Placebo" = "purple", "Treatment" = "darkgreen")) +
      labs(title = "Percentage of Patients in each Treatment Group", 
           fill = "Treatment", 
           caption = "Source: DIG (Digitalis Investigation Group) Trial",
           x = "Treatment Group",
           y= "Percentage (%)")
    ggplotly(tooltip = c("label1", "label2")) #this displays the treatment group and number of patients when you hover over it
  })
  #geom text was used to display the percentages on the bars in the barchart. position_stack(vjust = 0.5) placed this percentage in the center of the bar
  
  
  output$dig_table <- renderDT({ #using renderDT instead of renderDataTable as lecture 10 in posit cloud said that 'renderDataTable() is deprecated as of shiny 1.8.1.Please use DT::renderDT() instead'.
    datatable(dig.df)
  })
  
  output$codebook_table <- renderDT({
    datatable(codebook)
  })
  
  output$baseline_plot <- renderPlotly({
    
    variable <- input$baseline
    #if else statment used as we have different types of plots being generated based on the data type used as input.
   # continuous data
     if (variable == "AGE" |variable == "BMI" |variable == "KLEVEL" |variable == "CREAT" |variable == "DIABP" |variable == "SYSBP"){
      baseline_plot <- ggplot(dig.df, aes(x = TRTMT, y = .data[[variable]], fill = TRTMT)) +
      geom_boxplot(alpha = 0.6) +
      labs(
        title = paste(variable,  "Distribution by Treatment Group"), #paste used so the title adapts based on variable chosen, aka input pasted into title
        x = "Treatment Group",
        y = variable,   #input selected by user in dropdown
        fill = "Treatment"
      ) +
      scale_fill_manual(
        values = c("purple", "darkgreen"),
        labels = c("Placebo", "Digoxin")
      ) 
  } else {   #categorical data
    baseline_plot <- ggplot(dig.df, aes(x = TRTMT, fill = .data[[variable]])) +
      geom_bar(alpha = 0.6, position = "fill") +
      labs(
        title = paste(variable," Distribution by Treatment Group"),
        x = "Treatment Group",
        y = "Proportion of Patients",
        fill = variable
      ) +
      scale_fill_manual(
        values = c("purple", "darkgreen"),
        labels = c("Placebo", "Digoxin")
      )   #represent proportions in barchart
    
  }
    ggplotly(baseline_plot)
    
  })
   
  output$clinical_barchart <- renderPlotly({
    #two selected inputs from user below
    variable1 <- input$variable1
    variable2 <- input$variable2
    #if else used as we have to change legend based on inputs
    if (variable1 == "DEATH"){
      varcol1 <- "Alive"
      varcol2 <- "Dead"
      status <- "Vital Status"
    } else {
      varcol1 <- "Hospitalised"
      varcol2 <- "Not Hospitalised"
      status <- "Hospitalisation Status"
    }
    
   
    clinical_plotly <- ggplot(data = dig.df,
           mapping = aes(
            x= .data[[variable2]],  #x axis used selected input of variable2 aka medical history 
            y = 100 * (after_stat(count)/ sum(after_stat(count))), #percentage on y axis
            fill = .data[[variable1]])) +  #fill of plot uses selected input of variable1 aka clinical outcome
          geom_bar(alpha = 0.6, position = "fill") +
      scale_fill_manual(
        values= c("purple","darkgreen"),
        labels = c(varcol1, varcol2) #assign colour based on input, varcol passed from if else statement
        ) +
          facet_wrap(~TRTMT) +   #comparing treatment groups 
      labs(
            title = paste("Overall Patient", variable1, "by", variable2, "History"),
            fill = status,
            caption = "Source: DIG (Digitalis Investigation Group) Trial ",
            x = paste(variable2, "History"),   #using paste again for unique title based on selected input
            y = "percentage(%)"
          )
    ggplotly(clinical_plotly)
  })
  
  output$surv_KMplot <- renderPlotly({
    
    variable3 <- input$variable3
    age_range <- input$slider1
  
    
    dig.df_month <- dig.df %>%
      filter(AGE >= age_range[1], AGE <= age_range[2]) %>%   #take filtered data from slider
      mutate(Month = round(DEATHDAY/30))  #same conversion to months from assignment 4
      
    #reused code from survival analysis in assignment 4 with the necessary changes for this plot
    survfit_formula <- as.formula(
      paste("Surv(Month, DEATH == 'Death') ~" , variable3, " + TRTMT"))
    # formula to be used based on input, using paste() again as this is unique to whatever the user selects
    fit <- survfit(survfit_formula, data = dig.df_month)  #using data with Month column
    surv_summary <- summary(fit, times = seq(1, max(dig.df_month$Month, na.rm = TRUE), by = 1))
                
    surv_df <- data.frame(
          Month = surv_summary$time,
          Survival_Prob  = surv_summary$surv,
          Survival = surv_summary$surv * 100,
          Strata = surv_summary$strata
          ) %>%
    mutate(
      variable3   = ifelse(grepl(paste0(input$variable3, "=Yes"), Strata),
                           paste0(input$variable3, ": Yes"),
                           paste0(input$variable3, ": No")),
      TRTMT = ifelse(grepl("TRTMT=Treatment", Strata), "Treatment", "Placebo")
    ) 
    #create dataframe for plot, with Months to be used on x axis as time to event
    #survival probability from the summary generated
    #mutate to include our selected input for medical history aswell as TRTMT groups
       
    
  #if else used again, for unique choices of input for medical history by user              
  if (variable3 == "CVD") {
  status <- "CVD Status"
  } else if (variable3 == "WHF")
  { status <- "WHF Status"
  } else {status <- "DIG Status"
  }
                   
  KMplot <- ggplot(surv_df, aes(x = Month, y = Survival, color = .data[["variable3"]])) +
        geom_line() +
        geom_point(size = 0.8) +
        facet_wrap(~ TRTMT) + 
        scale_color_manual(values = c(
          "CVD: No" = "lightgreen", "CVD: Yes" = "purple",
          "WHF: No" = "lightgreen", "WHF: Yes" = "purple",
          "DIG: No" = "lightgreen", "DIG: Yes" = "purple")) + 
              labs(
              title = paste("Survival Probability Within Each Month by", variable3, "History, Stratified by Treatment Group"),
              x = "Time (Months)",
              y = "Survival Probability (%)",
              color = status,
              caption = " Source: DIG (Digitalis Investigation Group) Trial "
              ) +
              theme_minimal()
    
    ggplotly(KMplot)
  })
  
  
  #created a subset of data for the sliderInput in the relationships of variables section
  #this will be used for all 3 scatterplots
  slider_data <- reactive({ #reactive automatically updates code when input changes
    dig.df %>%
      filter(
        SYSBP >= input$sbp[1], #greater than or equal to min sys
        SYSBP <= input$sbp[2], #less than or equal to max sys
        DIABP >= input$dbp[1], #greater than or equal to min dia
        DIABP <= input$dbp[2]  #less than or equal to max dia
      )
  })
  
  output$sys_v_dia <- renderPlotly({
    svd <- ggplot(data = slider_data(), #using slider data
           mapping = aes(x = DIABP, y = SYSBP)) +
      geom_point(alpha = 0.9, color = "darkblue") + 
      labs(
        title = "Overall Linear Relationship Between Diastolic and Systolic Blood Pressure",
        subtitle = "Scatter Plot with Fitted Linear Regression Line ",
        x = "Diastolic Blood Pressure (mmHg)",
        y = "Systolic Blood Pressure (mmHg)",
        caption = "Source: DIG (Digitalis Investigation Group) Trial "
      )
    if (input$line) {
      svd <- svd + geom_smooth(method = "lm", color = "black", se = FALSE) #if 'show regression line' is checked the line will be displayed.
    }
    ggplotly(svd)
  })
  
  #filtered the data used if, else if and else statement for each of the radioButtons options
  dig_treatment <- reactive({
    if (input$treatment_group == "Treatment") {
      slider_data() %>% filter(TRTMT == "Treatment")  #using slider data
    }else if (input$treatment_group == "Placebo"){
        slider_data() %>% filter(TRTMT == "Placebo")
    }else{
        slider_data()
      }
  })
  
  output$treatment_relationship <- renderPlotly({
    trtmt <- ggplot(data = dig_treatment(),
                    aes(x = DIABP, y = SYSBP, color = TRTMT)) +
      geom_point(alpha = 0.6) +
      geom_smooth(method = "lm", color = "black", se = FALSE) + 
      scale_color_manual(values = c("Placebo" = "purple", "Treatment" = "darkgreen")) +
      labs(
        title = "Systolic vs. Diastolic Blood Pressure by Treatment Group",
        subtitle = "Comparing Linear Trends Between Placebo and Digoxin Treatment Groups",
        x = "Diastolic Blood Pressure (mmHg)",
        y = "Systolic Blood Pressure (mmHg)",
        color = "Treatment Group",
        caption = "Source: DIG (Digitalis Investigation Group) Trial "
      )
    ggplotly(trtmt)
  }) 
  
  output$treatment_table <- renderDT({
    datatable(dig_treatment(), options = list(scrollX = TRUE)) #used scrollX = TRUE so the table would fit in the box and allow the user to scroll to see the rest of the table
  })
  
  #used if, else if and else statement to cover all the radioButtons options 
  dig_hypertension <- reactive({
    if (input$hypertension_group == "Yes") {
      slider_data() %>% filter(HYPERTEN == "Yes") #using slider data
    }else if (input$hypertension_group == "No") {
      slider_data() %>% filter(HYPERTEN == "No")
    }else if (input$hypertension_group == "NA") {
      slider_data() %>% filter(is.na(HYPERTEN)) #used is.na as the value is missing. it is not displayed as "NA" in the data table
    }else{
      slider_data()
    }
  })
  
  output$hypertension_relationship <- renderPlotly({
    hyp <- ggplot(data = dig_hypertension(), 
                  aes(x = DIABP, y = SYSBP, color = HYPERTEN)) +
      geom_point(alpha = 0.9) +
      geom_smooth(method = "lm", color = "black", se = FALSE) +  #the line doesn't display for NA as it is only 1 point
      scale_color_manual(values = c("No" = "orange", "Yes" = "lightblue", "NA" = "grey")) + #different colours for different options
      labs(
        title = "Systolic vs. Diastolic Blood Pressure by Hypertension History",
        subtitle = "Comparing Linear Trends in Hypertensive vs. Non-Hypertensive Patients",
        x = "Diastolic Blood Pressure (mmHg)",
        y = "Systolic Blood Pressure (mmHg)",
        color = "Hypertension",
        caption = " Source: DIG (Digitalis Investigation Group) Trial "
      )
    ggplotly(hyp)
  })
  
  output$hypertension_table <- renderDT({
    datatable(dig_hypertension(), options = list(scrollX = TRUE))
  })
  }

shinyApp(ui, server)



