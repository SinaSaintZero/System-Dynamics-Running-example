
#----- The running example to demonstrate the SDSE module functionality---
# Author: Dr. Sina NAMAKI-ARAGHI ----
# This file just contain a simple system dynamics model to illustrate the funcitonality 
# of a larger module to be shared in another format
#---> Step 1: Please do install the required libraries:

library(dplyr)
library(tidyr)
library(deSolve)
library(ggplot2)

# ---> for repeatability of the results and functionality of the code:
# This ensures that no matter how many times the simulation is run the same 
# random values will be produced.
set.seed(42)

# -->identifying simulation criteria for preparing the running example's event log


Tmax <- 3600   # ->one-hour simulation
n_events <- 400

# Arrivals fluctuate in waves
arrivals <- data.frame(
  time = sort(runif(n_events, 0, Tmax)),
  rate = 3 + 2 * sin(runif(n_events, 0, 2*pi)) + rnorm(n_events, 0, 0.5)
)

# Completed (departures) events, lagged relative to arrivals
departures <- data.frame(
  end_time = sort(runif(n_events, 0, Tmax)),
  rate = 2 + 2 * sin((1:n_events) / 40) + rnorm(n_events, 0, 0.4)
)

# Simulated resource data
time_points <- seq(0, Tmax, by = 20)
resources_df <- data.frame(
  time = time_points,
  resource = sample(paste0("R", 1:3), length(time_points), replace = TRUE),
  server = 0.6 + 0.3 * sin(time_points / 250) + rnorm(length(time_points), 0, 0.05),
  queue = abs(2 + 1.5 * sin(time_points / 150 + 1) + rnorm(length(time_points), 0, 0.3))
)
resources_df$server <- pmin(pmax(resources_df$server, 0), 1)

# you can use the code below to visualize the event log
# head(resources_df); head(arrivals); head(departures)

# -->> Creating the system dynamics model by create_sd_model function

create_sd_model <- function(arrivals_df, produced_df, resources_df,
                            time_interval = 60, cost_per_busy_time = 10) {
  
  
  arrivals_df <- arrivals_df %>%
    mutate(time_bin = floor(time / time_interval) * time_interval) %>%
    group_by(time_bin) %>%
    summarise(arrivals = n(), .groups = "drop")
  
  produced_df <- produced_df %>%
    mutate(time_bin = floor(end_time / time_interval) * time_interval) %>%
    group_by(time_bin) %>%
    summarise(departures = n(), .groups = "drop")
  
  
  resources_df <- resources_df %>%
    mutate(time_bin = floor(time / time_interval) * time_interval) %>%
    group_by(resource, time_bin) %>%
    summarise(busy_time = sum(server), queue = mean(queue), .groups = "drop")
  
  resource_summary <- resources_df %>%
    group_by(time_bin) %>%
    summarise(total_busy_time = sum(busy_time), avg_queue = mean(queue), .groups = "drop")
  
  
  merged_df <- full_join(arrivals_df, produced_df, by = "time_bin") %>%
    full_join(resource_summary, by = "time_bin") %>%
    arrange(time_bin) %>%
    replace_na(list(arrivals = 0, departures = 0, total_busy_time = 0, avg_queue = 0))
  
  # interpolation functions
  arrival_fn  <- approxfun(merged_df$time_bin, merged_df$arrivals, rule = 2)
  departure_fn <- approxfun(merged_df$time_bin, merged_df$departures, rule = 2)
  busy_fn     <- approxfun(merged_df$time_bin, merged_df$total_busy_time, rule = 2)
  queue_fn    <- approxfun(merged_df$time_bin, merged_df$avg_queue, rule = 2)
  
  # Define system dynamics
  sd_model <- function(time, state, parameters) {
    with(as.list(state), {
      arr <- arrival_fn(time)
      dep <- departure_fn(time)
      busy <- busy_fn(time)
      queue <- queue_fn(time)
      dWIP <- max(arr - dep, -WIP)
      dFinished <- dep
      dCost <- busy * cost_per_busy_time
      dQueue <- queue
      
      list(c(dWIP, dFinished, dCost, dQueue))
    })
  }
  
  # Initial states
  state <- c(WIP = 20, Finished = 0, System_cost = 0, Queue_Level = 0)
  times <- seq(0, max(merged_df$time_bin), by = time_interval)
  
  result <- ode(y = state, times = times, func = sd_model, parms = NULL)
  as.data.frame(result)
}

# --> Run the system dynamics simulation model

result <- create_sd_model(arrivals, departures, resources_df,
                          time_interval = 60, cost_per_busy_time = 15)

#--> visualize by : head(result)

##---> visualizing the system's behavior

result_long <- result %>%
  pivot_longer(cols = c(WIP, Finished, System_cost, Queue_Level),
               names_to = "Variable", values_to = "Value")

ggplot(result_long, aes(x = time, y = Value, color = Variable)) +
  geom_line(size = 1) +
  theme_minimal(base_size = 14) +
  labs(title = "The running example System Dynamics with Arrivals and Departures",
       x = "Time (seconds)",
       y = "Value",
       color = "State Variable") +
  theme(legend.position = "bottom",
        plot.title = element_text(face = "bold", hjust = 0.5))


