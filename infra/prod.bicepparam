using './main.bicep'

param environment = 'prod'
param projectPrefix = 'campuscontinuo'
param tags = {
  Proyecto: 'CampusContinuo'
  Ambiente: 'prod'
  Materia: 'ComputacionEnLaNube'
  Responsable: 'AldoTorres'
}
