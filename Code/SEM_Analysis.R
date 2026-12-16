library(lavaan)
library(openxlsx)

repository <- ".."

input_files <- c(
  Western = "Western Himalaya/Drivers Analysis/SEM/Western_SEM_Data_Fireseason_2001_2024.csv",
  Central = "Central Himalaya/Drivers Analysis/SEM/Central_SEM_Data_Fireseason_2001_2024.csv",
  Eastern = "Eastern Himalaya/Drivers Analysis/SEM/Eastern_SEM_Data_Fireseason_2001_2024.csv"
)

column_names <- c("Year", "Region", "Burned_Area", "LST", "Precipitation",
                  "VPD", "CWD", "NDVI", "PopDensity", "Ignition")
model_vars <- column_names[3:10]

data_std <- lapply(input_files, function(f) {
  d <- read.csv(file.path(repository, f), fileEncoding = "UTF-8-BOM")
  names(d) <- column_names
  d[model_vars] <- scale(d[model_vars])
  d
})

model <- "
  VPD         ~ a1*LST
  NDVI        ~ a2*LST
  CWD         ~ b1*VPD + b2*NDVI + b3*Precipitation + b4*LST
  Ignition    ~ c1*CWD + c2*LST + c3*PopDensity
  Burned_Area ~ d1*CWD + d2*Ignition

  NDVI ~~ VPD
  LST  ~~ Precipitation
  PopDensity ~~ LST + Precipitation

  precip_indirect := b3*(c1*d2 + d1)
  lst_indirect    := (a1*b1 + a2*b2 + b4)*(c1*d2 + d1) + c2*d2
  vpd_indirect    := b1*(c1*d2 + d1)
  ndvi_indirect   := b2*(c1*d2 + d1)
  cwd_indirect    := c1*d2
  pop_indirect    := c3*d2
"

indirect_names <- c(precip_indirect = "Precipitation -> Burned_Area",
                    lst_indirect    = "LST -> Burned_Area",
                    vpd_indirect    = "VPD -> Burned_Area",
                    ndvi_indirect   = "NDVI -> Burned_Area",
                    cwd_indirect    = "CWD -> Burned_Area",
                    pop_indirect    = "PopDensity -> Burned_Area")

fits <- lapply(data_std, function(d) {
  set.seed(123)
  sem(model, data = d, se = "bootstrap", bootstrap = 1000)
})

bollen_stine_p <- sapply(data_std, function(d) {
  set.seed(123)
  fit_bs <- sem(model, data = d, test = "bollen.stine", bootstrap = 1000)
  lavInspect(fit_bs, "test")$bollen.stine$pvalue
})

get_table <- function(fit, region, op) {
  pe <- parameterEstimates(fit, standardized = TRUE)
  pe <- pe[pe$op == op & pe$lhs != pe$rhs, ]
  effect <- switch(op,
                   "~"  = paste(pe$rhs, "->", pe$lhs),
                   "~~" = paste(pe$lhs, "<->", pe$rhs),
                   ":=" = unname(indirect_names[pe$lhs]))
  data.frame(Region = region, Effect = effect,
             beta = round(pe$std.all, 3), SE = round(pe$se, 3), p = round(pe$pvalue, 3))
}
collect <- function(op) {
  do.call(rbind, lapply(names(fits), function(r) get_table(fits[[r]], r, op)))
}

direct_effects   <- collect("~")
indirect_effects <- collect(":=")
covariances      <- collect("~~")

model_fit <- sapply(names(fits), function(r) c(
  "R2 (Ignition)"    = unname(lavInspect(fits[[r]], "rsquare")["Ignition"]),
  "R2 (Burned_Area)" = unname(lavInspect(fits[[r]], "rsquare")["Burned_Area"]),
  "Bollen-Stine p"   = unname(bollen_stine_p[r]),
  "CFI"              = unname(fitMeasures(fits[[r]], "cfi"))
))
model_fit <- data.frame(Measure = rownames(model_fit), round(model_fit, 3), row.names = NULL)

write.xlsx(list(Direct_effects   = direct_effects,
                Indirect_effects = indirect_effects,
                Covariances      = covariances,
                Model_fit        = model_fit),
           file = "SEM_results.xlsx")

print(direct_effects)
print(indirect_effects)
print(covariances)
print(model_fit)