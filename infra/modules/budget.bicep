// ── Budget Alert Azure ────────────────────────────────────────
// Alerte email si dépenses > seuil (gratuit, pas de coût)
// Scope : Resource Group entier

targetScope = 'resourceGroup'

@description('Email pour recevoir les alertes budget')
param alertEmail string

@description('Seuil en USD avant alerte (défaut $10)')
param budgetAmountUsd int = 10

var budgetName = 'kayon-budget-alert'

resource budget 'Microsoft.Consumption/budgets@2021-10-01' = {
  name: budgetName
  properties: {
    category: 'Cost'
    amount: budgetAmountUsd
    timeGrain: 'Monthly'
    timePeriod: {
      startDate: '2026-01-01'
    }
    notifications: {
      // Alerte à 80% du budget
      alertAt80Percent: {
        enabled: true
        operator: 'GreaterThan'
        threshold: 80
        thresholdType: 'Actual'
        contactEmails: [alertEmail]
      }
      // Alerte à 100% du budget
      alertAt100Percent: {
        enabled: true
        operator: 'GreaterThan'
        threshold: 100
        thresholdType: 'Actual'
        contactEmails: [alertEmail]
      }
      // Alerte prévision dépassement
      alertForecast: {
        enabled: true
        operator: 'GreaterThan'
        threshold: 100
        thresholdType: 'Forecasted'
        contactEmails: [alertEmail]
      }
    }
  }
}

output budgetName string = budget.name
