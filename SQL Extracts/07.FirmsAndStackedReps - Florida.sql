--select c.*,f.* from
--[dbo].[firms] f
--inner join [dbo].[IA_ADV_Base_A] ff on RIAFirmCRD = [1E1]
--inner join [dbo].[IA_Schedule_D_5K3] c on ff.FilingID = c.[Filing ID]
--where f.RIAFirmName like '%Bedel fin%'
--and ff.YearMthRnk =1

--declare @crd as int  = 121534

--select * from [firms] where RIAFirmCRD =  @crd 
--select * from [IA_ADV_Base_A] where [1E1] =  @crd 
--select * from [IA_Schedule_D_5K3] where [Filing ID] = 1941075

--select c.* ,f.* from [dbo].[firms] f
--left join [dbo].[IA_ADV_Base_A] ff on RIAFirmCRD = [1E1]
--left join [dbo].[IA_Schedule_D_5K3] c on ff.FilingID = c.[Filing ID]
--where RIAFirmCRD =  @crd 
--order by YearMth desc

--select * from [dbo].[IA_ADV_Base_A] 
--=============================================================================
--EXEC usp_Create_Clustered_Indexes

IF OBJECT_ID('tempdb.dbo.#RIAFirmCRDToKeep', 'U') IS NOT NULL
  DROP TABLE #RIAFirmCRDToKeepPerCustody; 
  
IF OBJECT_ID('tempdb.dbo.#RIAFirm_FilteredOnAssets', 'U') IS NOT NULL
  DROP TABLE #RIAFirm_FilteredOnAssets; 

IF OBJECT_ID('tempdb.dbo.#FilteredFirms', 'U') IS NOT NULL
  DROP TABLE #FilteredFirms;

IF OBJECT_ID('tempdb.dbo.#FilteredFirmsInRegion', 'U') IS NOT NULL
  DROP TABLE #FilteredFirmsInRegion;

IF OBJECT_ID('tempdb.dbo.#FilteredFirmsInRegionAndCustody', 'U') IS NOT NULL
  DROP TABLE #FilteredFirmsInRegionAndCustody;

IF OBJECT_ID('tempdb.dbo.#RIAFirmCRDToKeepPerCustody', 'U') IS NOT NULL
  DROP TABLE #RIAFirmCRDToKeepPerCustody;

IF OBJECT_ID('tempdb.dbo.#FinalFirmsFilteredOnDistance', 'U') IS NOT NULL
  DROP TABLE #FinalFirmsFilteredOnDistance;

IF OBJECT_ID('tempdb.dbo.#FilteredFirmsInRegionAndCustodyAndAssets', 'U') IS NOT NULL
	DROP TABLE #FilteredFirmsInRegionAndCustodyAndAssets;

--select * from [dbo].[firms] f
--select * from [dbo].[IA_ADV_Base_A] where YearMthRnk =1

--------------------------------------------------------------------------------
-- Original Firms
--------------------------------------------------------------------------------
--select c.*,f.* ,ff.[1J-State],CAST(Left(IsNull(ff.[1J-Postal],0),5) as bigint) as [1J-Postal]
--into #FilteredFirms
--from [dbo].[firms] f
--inner join [dbo].[IA_ADV_Base_A] ff on RIAFirmCRD = [1E1]
--inner join [dbo].[IA_Schedule_D_5K3] c on ff.FilingID = c.[Filing ID]
--where
--(
--	MainOffice_State in ('MD','VA','PA','DC') 
--	or  
--	[1J-State] in ('MD','VA','PA','DC') -- or theres an employee with an address in the location
--) 
--and ff.YearMthRnk =1
-------

--------------------------------------------------------------------------------
-- Alternative
--------------------------------------------------------------------------------
--We'll use only Views and ignore the Firms from xml
--------------------------------------------------------------------------------
select 
ff.* ,[1J-Postal_ZipCode5]  as [1J-Postal5]
,c.[5K(3)(a)],c.[5K(3)(b)]
into #FilteredFirmsInRegion
from [dbo].[vw_IA_ADV_Base_A] ff
inner join [dbo].[IA_Schedule_D_5K3] c on ff.[Filing ID] = c.[Filing ID]
where
(
	MainOffice_State in ('MA','CT','RI','NH') 
	or  
	[1J-State] in ('MA','CT','RI','NH') -- or theres an employee with an address in the location
) 
and ff.YearMthRnk =1

;with cte as  -- lets grab Maryland
(
	select * from #FilteredFirmsInRegion  
)
, cte2 as -- keep only where CS,Fidelity,Pershing
(
select Distinct RIAFirmCRD  from cte 
where 
	[5K(3)(a)] like '%CHARLES SCHWAB%'	OR	[5K(3)(a)] like '%FIDELITY%' 	OR 	[5K(3)(a)] like '%Pershing%' 	OR 	[5K(3)(a)] like '%BNY Mellon%' 	OR 	[5K(3)(a)] like '%Ameritrade%'	OR 	[5K(3)(a)] like '%National Financial%'	OR 	[5K(3)(a)] like '%NFS%'
	OR [5K(3)(b)] like '%CHARLES SCHWAB%'	OR	[5K(3)(b)] like '%FIDELITY%' 	OR 	[5K(3)(b)] like '%Pershing%' 	OR 	[5K(3)(b)] like '%BNY Mellon%' 	OR 	[5K(3)(b)] like '%Ameritrade%'	OR 	[5K(3)(b)] like '%National Financial%'	OR 	[5K(3)(b)] like '%NFS%'
)
,
 cte3 as -- keep only where not these guys
(
	select Distinct RIAFirmCRD  from cte 
	where 
		([5K(3)(a)] like '%LPL F%'
		OR
		[5K(3)(a)] like '%Raymond Ja%')
)
select RIAFirmCRD 
into #RIAFirmCRDToKeepPerCustody 
from cte2
Except 
select RIAFirmCRD from cte3

----------------------------------------------------------------------------------
;with cte AS
(
	--select RIAFirmCRD,RIAFirmName,MainOffice_Address1 as Address1 ,MainOffice_City as City ,MainOffice_State as [State],MainOffice_ZipCode as Zip5 from [dbo].[firms] f where RIAFirmCRD in (select * from #RIAFirmCRD)
	select RIAFirmCRD,RIAFirmName,MainOffice_Address1 as Address1 ,MainOffice_City as City ,MainOffice_State as [State],MainOffice_ZipCode5  as Zip5 from [dbo].[vw_IA_ADV_Base_A] f where RIAFirmCRD in (select * from #RIAFirmCRDToKeepPerCustody)
	union all
	--select [1E1],[1A], [1J-Street 1],[1J-City],[1J-State],CAST(Left(Isnull([1J-Postal],'0'),5) as bIGINT) Zip5  from [IA_ADV_Base_A] where [1E1] in (select * from #RIAFirmCRD)
	select RIAFirmCRD,RIAFirmName, [1J-Street 1],[1J-City],[1J-State],[1J-Postal_ZipCode5] from [dbo].[vw_IA_ADV_Base_A]  where RIAFirmCRD in (select * from #RIAFirmCRDToKeepPerCustody)
), cte2 as 
(
	select distinct * from cte 
	WHERE [State] in ('MA','CT','RI','NH')
), cte3 as 
(
select *, ROW_NUMBER() OVER(Partition by RIAFirmCRD,Zip5 Order by Zip5) as rnk  from cte2	--order by RIAFirmName
)
select * 
into #FilteredFirmsInRegionAndCustody
from cte3 where rnk =1
order by RIAFirmName

------------------------------------------------------------

select ff.*,f.Number_Employees,f.[Number_IAReps],f.[Number_BDReps],f.TotalAssetsInMillions--, f.FirmWebsite,f.TotalAccounts
into #FilteredFirmsInRegionAndCustodyAndAssets
from #FilteredFirmsInRegionAndCustody ff inner join [dbo].[vw_IA_ADV_Base_A] f on ff.RIAFirmCRD = f.RIAFirmCRD
where TotalAssetsInMillions between 200 and 10000
and  f.YearMthRnk =1

-------------------------------------------------------------------------------------------------------------------------------
Declare @BaseLat as float 
Declare @BaseLon as float  
Declare @BaseZip5 as int = 02128
SELECT @BaseLat = Latitude,@BaseLon = Longitude from [dbo].[latlon] where Zip5 = @BaseZip5

;with cte as 
(
	Select A.* ,B.Latitude,B.Longitude
	, cast(dbo.GeographyDistanceMiles(isnull(Latitude,0),isnull(Longitude,0), @BaseLat, @BaseLon) as int) AS DistanceMiles
	,@BaseLat as 'BaseLatitude',@BaseLon as 'BaseLongitude'
	from  #FilteredFirmsInRegionAndCustodyAndAssets  A
	left join [dbo].[latlon] B on A.Zip5 = B.Zip5
--order by A.RIAFirmName
)
select * 
into #FinalFirmsFilteredOnDistance
from cte 
where DistanceMiles < 60
order by RIAFirmName

---------------------------------------------------------------------------------------------------------------
-- Final filtered Firms
---------------------------------------------------------------------------------------------------------------
select * from #FinalFirmsFilteredOnDistance  where RIAFirmCRD in (118113) order by RIAFirmName
select * from #FilteredFirmsInRegionAndCustodyAndAssets where RIAFirmCRD in (118113)

---------------------------------------------------------------------------------------------------------------
-- Final filtered Firms & Reps
---------------------------------------------------------------------------------------------------------------
select  I.firstNm + ' ' + I.lastNm as Rep ,I.firstNm as RepFirstName , I.lastNm as RepLAstName  , #FinalFirmsFilteredOnDistance.* 
from #FinalFirmsFilteredOnDistance left join [dbo].[individuals] I on [RIAFirmCRD] = orgpk
order by RIAFirmName
----------------------------------------------------------------------------------
select * from [individuals]
----------------------------------------------------------------------------------

/*
----------------------------------------------------------------------------------
*/