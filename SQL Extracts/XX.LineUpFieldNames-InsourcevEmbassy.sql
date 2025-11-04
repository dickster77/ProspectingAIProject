SELECT TOP (1000) [RIAFirmCRD]
      ,[firm_name]
      ,[firm_crd]
	  ,[asset_allocation_exchange_traded_equity_securities]
	  ,[asset_allocation_securities_issued_pooled_investment]
      ,[asset_allocation_securities_issued_registered_investment_companies]
	   ,[asset_allocation_investment_grade_corporate_bonds]
      ,[asset_allocation_cash_and_equivalents]
      ,[asset_allocation_exchange_traded_debt_securities]
      ,[asset_allocation_us_government_agency_bonds]
      ,[asset_allocation_us_state_local_bonds]
      
      ,[asset_allocation_non_investment_grade_corporate_bonds]
      ,[asset_allocation_sovereign_bonds]
      
      ,[asset_allocation_derivatives]
      ,[asset_allocation_other_securities]
      ,[custodians]
      ,[discretionary_aum]
      ,[non_discretionary_aum]
      ,[total_accounts]
      ,[high_net_worth_clients]
      ,[other_individuals_clients]
      ,[broker_dealer_reps]
      ,[total_employees]
      ,[advisory_employees]

	  ,[firm_legal_name]
      ,[rating]
      ,[rating_rationale]
      ,[notable_characteristics]
      ,[aum]
      ,[average_account_size]
      ,[key_contacts]
      ,[investment_strategy]
  FROM [ProspectingAIProject].[dbo].[AIOutput]
  where [firm_crd]  =130678

--select YearMthRnk,[Filing ID], RIAFirmCRD
--, PercentAssets_Individuals, PercentAssets_HNWIndividuals, PercentAssets_Banks, PercentAssets_InvestmentCompanies, PercentAssets_BusinessDevelopmentCompanies
--, PercentAssets_OtherPooledVehicles, PercentAssets_RetirementPlans, PercentAssets_Charities, PercentAssets_Municipalities, PercentAssets_OtherInvestmentAdvisers
--, PercentAssets_InsuranceCompanies, PercentAssets_SovereignOrForeign, PercentAssets_Corporations, PercentAssets_Other
--, TotalAssetsInMillions, NumberOfAccounts, AverageAccountSizeInMillions
--from [dbo].[vw_IA_ADV_Base_A] where [RIAFirmCRD]  =130678 and YearMthRnk =1


select 
YearMth, [Filing ID], SMA_PercentAssets_Equity_ExchangeTraded, SMA_PercentAssets_PrivateFunds, SMA_PercentAssets_MutualFunds, SMA_PercentAssets_Bonds_InvestmentGradeCorporate, SMA_PercentAssets_CashandEquivalents, SMA_PercentAssets_Bonds_Sovereign, SMA_PercentAssets_Equity_NonExchangeTraded, SMA_PercentAssets_Bonds_USGovernmentAgency, SMA_PercentAssets_Bonds_Municipal, SMA_PercentAssets_Bonds_NonInvestmentGradeCorporate, SMA_PercentAssets_Derivatives
, SMA_AssetsInMillions_Equity_ExchangeTraded, SMA_AssetsInMillions_Equity_NonExchangeTraded, SMA_AssetsInMillions_Bonds_USGovernmentAgency, SMA_AssetsInMillions_Bonds_Municipal, SMA_AssetsInMillions_Bonds_Sovereign, SMA_AssetsInMillions_Bonds_InvestmentGradeCorporate, SMA_AssetsInMillions_Bonds_NonInvestmentGradeCorporate, SMA_AssetsInMillions_Derivatives, SMA_AssetsInMillions_MutualFunds, SMA_AssetsInMillions_PrivateFunds, SMA_AssetsInMillions_CashandEquivalents
from  [dbo].[vw_IA_Schedule_D_5K1_wAssetsInMillions] where [Filing ID]  =1965893