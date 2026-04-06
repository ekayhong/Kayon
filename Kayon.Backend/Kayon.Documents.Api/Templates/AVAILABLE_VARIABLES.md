# Variables disponibles pour templates documents

Ce fichier regroupe les variables utilisables dans les templates HTML.

## Property

- {{property.id}}
- {{property.propertyCode}}
- {{property.reference}}
- {{property.internalCode}}
- {{property.keyNumber}}
- {{property.title}}
- {{property.description}}
- {{property.type}}
- {{property.transactionType}}
- {{property.status}}
- {{property.price}}
- {{property.netSellerPrice}}
- {{property.agencyFeesIncludedPrice}}
- {{property.monthlyRent}}
- {{property.monthlyCharges}}
- {{property.propertyTax}}
- {{property.housingTax}}
- {{property.agencyCommission}}
- {{property.securityDeposit}}
- {{property.rentalAgencyFees}}
- {{property.minRent}}
- {{property.maxRent}}
- {{property.rentalType}}
- {{property.rentalDuration}}
- {{property.averageAnnualCharges}}
- {{property.chargeDetails}}
- {{property.hotWaterType}}
- {{property.zoneTendue}}
- {{property.interdictionLouer}}
- {{property.beddingsCount}}
- {{property.minOccupants}}
- {{property.maxOccupants}}
- {{property.tenantPercentageRent}}
- {{property.tenantSelectionFees}}
- {{property.leaseWritingFees}}
- {{property.fileFees}}
- {{property.inventoryFees}}
- {{property.otherAgencyFees}}
- {{property.autoCalculateTenantFees}}
- {{property.percentageBasedCalculation}}
- {{property.landlordPercentageRent}}
- {{property.landlordSelectionFees}}
- {{property.landlordLeaseWritingFees}}
- {{property.landlordFileFees}}
- {{property.landlordInventoryFees}}
- {{property.landlordOtherAgencyFees}}
- {{property.landlordTotalFees}}
- {{property.autoCalculateLandlordFees}}
- {{property.landlordPercentageBasedCalculation}}
- {{property.livingArea}}
- {{property.landArea}}
- {{property.totalArea}}
- {{property.livingRoomArea}}
- {{property.terraceArea}}
- {{property.gardenArea}}
- {{property.cadastralArea}}
- {{property.totalFloorArea}}
- {{property.groundFootprintArea}}
- {{property.groundFootprint}}
- {{property.maxHeight}}
- {{property.setbackDistance}}
- {{property.zoneAArea}}
- {{property.rooms}}
- {{property.bedrooms}}
- {{property.bathrooms}}
- {{property.roomsCount}}
- {{property.bedroomsCount}}
- {{property.bathroomsCount}}
- {{property.showerRoomsCount}}
- {{property.toiletsCount}}
- {{property.floor}}
- {{property.buildingFloorsCount}}
- {{property.orientation}}
- {{property.constructionYear}}
- {{property.constructionType}}
- {{property.heatingType}}
- {{property.kitchenType}}
- {{property.floorAlias}}
- {{property.view}}
- {{property.exposure}}
- {{property.generalCondition}}
- {{property.isCoProperty}}
- {{property.lotsCount}}
- {{property.coproAnnualChargesQuota}}
- {{property.coproTotalLots}}
- {{property.ongoingProcedures}}
- {{property.nominationType}}
- {{property.hasBackupPlan}}
- {{property.isCarrezLaw}}
- {{property.energyLabel}}
- {{property.climateLabel}}
- {{property.energyCostMinMax}}
- {{property.energyReferenceYear}}
- {{property.energyDiagnosis}}
- {{property.authorizedActivity}}
- {{property.legalForm}}
- {{property.leaseType}}
- {{property.chargePeriodicity}}
- {{property.rentPeriodicity}}
- {{property.paymentFrequency}}
- {{property.propertyTaxChargedToTenant}}
- {{property.sector}}
- {{property.publicTown}}
- {{property.publicPostalCode}}
- {{property.propertyNature}}
- {{property.availableDate}}
- {{property.reducedFeesDate}}
- {{property.listedDate}}
- {{property.soldDate}}
- {{property.mandateType}}
- {{property.mandateNumber}}
- {{property.landRegistryReference}}
- {{property.lotNumber}}
- {{property.privateComment}}
- {{property.isSignboardDisplayed}}
- {{property.isWindowDisplayEnabled}}
- {{property.owner}}
- {{property.buyerContact}}
- {{property.ownerContactId}}
- {{property.notaryContactId}}
- {{property.syndicContactId}}
- {{property.salesOrigin}}
- {{property.saleReason}}
- {{property.agencyId}}
- {{property.negotiatorUserId}}

### Property > Address

- {{property.address.street}}
- {{property.address.city}}
- {{property.address.postalCode}}
- {{property.address.zipCode}}
- {{property.address.district}}
- {{property.address.country}}

### Property > Medias

- {{property.medias.size}}
- {{property.medias[0].url}}
- {{property.medias[0].description}}
- {{property.medias[0].id}}
- {{property.medias[0].type}}
- {{property.medias[0].order}}

Boucle:

- {{ for photo in property.medias }}
- {{photo.url}}
- {{photo.description}}
- {{photo.id}}
- {{photo.type}}
- {{photo.order}}
- {{for.index}}
- {{ end }}

## Agency

- {{agency.id}}
- {{agency.code}}
- {{agency.name}}
- {{agency.logo}}
- {{agency.logoUrl}}
- {{agency.email}}
- {{agency.phone}}
- {{agency.address}}
- {{agency.website}}
- {{agency.siret}}
- {{agency.businessId}}
- {{agency.establishmentId}}
- {{agency.legalForm}}
- {{agency.nafApeCode}}
- {{agency.managerName}}
- {{agency.vatIntraCommunity}}
- {{agency.geographicArea}}
- {{agency.brandColor}}

## Contact

- {{contact.firstName}}
- {{contact.lastName}}
- {{contact.fullName}}
- {{contact.email}}
- {{contact.phone}}
- {{contact.role}}

## Document

Variables spécifiques au document et au contexte de gestion/mandat :

- {{document.reference}}
- {{document.signatureCity}}
- {{document.signatureDate}}
- {{document.delegationScope}}
- {{document.worksAuthorizationLimit}}
- {{document.startDate}}
- {{document.endDate}}
- {{document.durationMonths}}
- {{document.managementFees}}
- {{document.renewalAndTerminationTerms}}
- {{document.specialConditions}}
- {{document.trustAccountNumber}}
- {{document.rentPaymentFrequency}}
- {{document.paymentTimeLimit}}
- {{document.managementFeesPercentage}}
- {{document.emergencyWorksAuthorized}}
- {{document.accountingFrequency}}
- {{document.communicationMethod}}
- {{document.claimsProcedure}}
- {{document.terminationNoticeDelay}}
- {{document.anticipatedTerminationTerms}}
- {{document.terminationFees}}
- {{document.mandateeInsuranceNumber}}
- {{document.mandateeGuarantee}}
- {{document.competentCourt}}

## Agent

Variables relatives à l'agent/responsable de gestion :

- {{agent.fullName}}
- {{agent.firstName}}
- {{agent.lastName}}
- {{agent.email}}
- {{agent.phone}}
- {{agent.role}}
- {{agent.title}}
- {{agent.cardNumber}}

## Date

Variables de date et heure :

- {{date.today}}
- {{date.now}}
- {{date.year}}
- {{date.month}}
- {{date.day}}

## Notes

- Certains scopes peuvent etre absents selon le flux de generation utilise.
- Si un scope est absent, les variables correspondantes seront rendues vides.
- Pour les templates de type mandat locatif, privilegier `property.type` (et non `property.propertyType`).
