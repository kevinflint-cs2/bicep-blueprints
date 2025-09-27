param location string = resourceGroup().location
param storageAccountName string
param skuName string = 'Standard_LRS'

module storage './modules/storage.bicep' = {
  name: 'storageModule'
  params: {
    location: location
    storageAccountName: storageAccountName
    skuName: skuName
  }
}

output storageAccountId string = storage.outputs.id
