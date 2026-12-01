using './main.bicep'

param environment = 'dev'
param projectPrefix = 'campuscontinuo'
param tags = {
  Proyecto: 'CampusContinuo'
  Ambiente: 'dev'
  Materia: 'ComputacionEnLaNube'
  Responsable: 'AldoTorres'
}
