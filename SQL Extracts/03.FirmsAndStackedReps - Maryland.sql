--select c.*,f.* from
--[dbo].[firms] f
--inner join [dbo].[IA_ADV_Base_A] ff on RIAFirmCRD = [1E1]
--inner join [dbo].[IA_Schedule_D_5K3] c on ff.FilingID = c.[Filing ID]
--where f.RIAFirmName like '%Bedel fin%'
--and ff.YearMthRnk =1

declare @crd as int  = 121534

select * from [firms] where RIAFirmCRD =  @crd 
select * from [IA_ADV_Base_A] where [1E1] =  @crd 
select * from [IA_Schedule_D_5K3] where [Filing ID] = 1941075

select c.* ,f.* from [dbo].[firms] f
left join [dbo].[IA_ADV_Base_A] ff on RIAFirmCRD = [1E1]
left join [dbo].[IA_Schedule_D_5K3] c on ff.FilingID = c.[Filing ID]
where RIAFirmCRD =  @crd 
order by YearMth desc

select * from [dbo].[IA_ADV_Base_A] 
--=============================================================================
IF OBJECT_ID('tempdb.dbo.#RIAFirmCRD', 'U') IS NOT NULL
  DROP TABLE #RIAFirmCRD; 
  
IF OBJECT_ID('tempdb.dbo.#RIAFirm_FilteredOnAssets', 'U') IS NOT NULL
  DROP TABLE #RIAFirm_FilteredOnAssets; 

IF OBJECT_ID('tempdb.dbo.#FilteredFirms', 'U') IS NOT NULL
  DROP TABLE #FilteredFirms;

IF OBJECT_ID('tempdb.dbo.#f', 'U') IS NOT NULL
  DROP TABLE #f;

IF OBJECT_ID('tempdb.dbo.#fff', 'U') IS NOT NULL
  DROP TABLE #fff;

--select * from [dbo].[firms] f
--select * from [dbo].[IA_ADV_Base_A] where YearMthRnk =1

select c.*,f.* ,ff.[1J-State],CAST(Left(IsNull(ff.[1J-Postal],0),5) as bigint) as [1J-Postal]
into #FilteredFirms
from [dbo].[firms] f
inner join [dbo].[IA_ADV_Base_A] ff on RIAFirmCRD = [1E1]
inner join [dbo].[IA_Schedule_D_5K3] c on ff.FilingID = c.[Filing ID]
where
(
	MainOffice_State in ('MD','VA','PA','DC') 
	or  
	[1J-State] in ('MD','VA','PA','DC') 
) 
and ff.YearMthRnk =1
-----
--and RIAFirmCRD = 307273
---

 select * from  #FilteredFirms where RIAFirmCRD = 307273

; with cte as  -- lets grab Maryland
(
	select * from #FilteredFirms  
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
into #RIAFirmCRD 
from cte2
Except 
select RIAFirmCRD from cte3

select * from #RIAFirmCRD where RIAFirmCRD =107347
----------------------------------------------------------------------------------
;with cte AS
(
	select RIAFirmCRD,RIAFirmName,MainOffice_Address1 as Address1 ,MainOffice_City as City ,MainOffice_State as [State],MainOffice_ZipCode as Zip5 from [dbo].[firms] f where RIAFirmCRD in (select * from #RIAFirmCRD)
	union all
	select [1E1],[1A], [1J-Street 1],[1J-City],[1J-State],CAST(Left(Isnull([1J-Postal],'0'),5) as bIGINT) Zip5  from [IA_ADV_Base_A] where [1E1] in (select * from #RIAFirmCRD)
), cte2 as 
(
	select distinct * from cte 
	WHERE [State] in ('MD','VA','DC','PA')
), cte3 as 
(
select *, ROW_NUMBER() OVER(Partition by RIAFirmCRD,Zip5 Order by Zip5) as rnk  from cte2	--order by RIAFirmName
)
select * 
into #f
from cte3 where rnk =1
order by RIAFirmName

------------------------------------------------------------
select * from #f where RIAFirmCRD = 116291
select * from [dbo].[firms] f where RIAFirmCRD = 116291
------------------------------------------------------------

select ff.*, f.FirmWebsite,f.Number_Employees,f.Total_IAReps,f.Total_BDReps,f.TotalAccounts,f.TotalAssetsInMillions
into #fff
from #f ff inner join [dbo].[firms] f on ff.RIAFirmCRD = f.RIAFirmCRD
where TotalAssetsInMillions between 200 and 10000

Select * from  #fff  A
left join [dbo].[latlon] B on A.Zip5 = B.Zip5
order by A.RIAFirmName



Declare @BaseLat as float 
Declare @BaseLon as float  
Declare @BaseZip5 as int = 21117
SELECT @BaseLat = Latitude,@BaseLon = Longitude from [dbo].[latlon] where Zip5 = @BaseZip5

;with cte as 
(
	Select A.* ,B.Latitude,B.Longitude
	, cast(dbo.GeographyDistanceMiles(isnull(Latitude,0),isnull(Longitude,0), @BaseLat, @BaseLon) as int) AS DistanceMiles
	,@BaseLat as 'BaseLatitude',@BaseLon as 'BaseLongitude'
	from  #fff  A
	left join [dbo].[latlon] B on A.Zip5 = B.Zip5
--order by A.RIAFirmName
)
select * from cte 
where DistanceMiles < 60
order by RIAFirmName


--select #fff.* , I.firstNm + ' ' + I.lastNm as Rep  
--from #fff left join [dbo].[individuals] I on [RIAFirmCRD] = orgpk
--order by RIAFirmName







/*

----------------------------------------------------------------------------------
select * from #RIAFirm_FilteredOnAssets
----------------------------------------------------------------------------------


select * from #t

SELECT *, I.firstNm + ' ' + I.lastNm as Rep  from #T
left join [dbo].[individuals] I on [RIAFirmCRD] = orgpk

----------------------------------------------------------------------------------
select * from #RIAFirm_FilteredOnAssets
select * from [dbo].[latlon2]

--select f.*,ll2.Zip5,ll2.Latitude,ll2.Longitude 
--into #T
--from ( SELECT DISTINCT YearMth,	[Filing ID],	RIAFirmCRD,	RIAFirmName,	RIALegalFirmName,	RegistrationDate_Full,	DateADVLastAmended,	MainOffice_Address1,	MainOffice_Address2,	MainOffice_City,	MainOffice_State,	mainaddr_Cntry,	mainaddr_PostlCd,	mainaddr_PhNb,	FirmWebsite	Number_Employees,	Total_IAReps,	Total_BDReps,	TotalAccounts,	TotalAssetsInMillions,	MainOffice_ZipCode,	MainOffice_ZipCode4,	[1J-State],	[1J-Postal]
--from #RIAFirm_FilteredOnAssets) F
--left join [dbo].[latlon2] ll2 on (F.MainOffice_ZipCode =ll2.zip5  OR F.[1J-Postal]=ll2.zip5)
--order by RIAFirmName


--To keep 1 row company an stach the  Reps

select f.*, I.firstNm + ' ' + I.lastNm as Rep from #RIAFirm_FilteredOnAssets F
left join [dbo].[individuals] I on [RIAFirmCRD] = orgpk
order by RIAFirmCRD

df = pd.read_clipboard()
df['rnk'] = df[['RIAFirmCRD','Rep']].groupby('RIAFirmCRD').rank(method='first')
df['rnk']= df['rnk'].fillna(1)
df.set_index('RIAFirmCRD').join(df[['RIAFirmCRD','Rep','rnk']].set_index(['RIAFirmCRD','rnk']).unstack(['rnk']).droplevel(0, axis='columns')).sort_values(by ='RIAFirmName').to_clipboard()



--select f.*,c.*,ff.* 
--	from [dbo].[firms] f
--	inner join [dbo].[IA_ADV_Base_A] ff on RIAFirmCRD = [1E1]
--	inner join [dbo].[IA_Schedule_D_5K3] c on ff.FilingID = c.[Filing ID]
--	where
--	--MainOffice_State = 'MD'
--	--and 
--	--ff.YearMthRnk =1
--	--and 
--	RIAFirmCRD = 137958


--	select * from [dbo].[firms] f where [RIAFirmName] like 'Ack%'
--	RIAFirmCRD = 137958
--	select * from [dbo].[IA_ADV_Base_A] where [1E1] = 137958


--	exec sp_spaceused 'firms'

CREATE OR ALTER FUNCTION dbo.GeographyDistanceMiles
(
    @lat1 FLOAT, @lon1 FLOAT,
    @lat2 FLOAT, @lon2 FLOAT
)
RETURNS FLOAT
AS
BEGIN
    DECLARE @g1 geography = geography::Point(@lat1, @lon1, 4326);
    DECLARE @g2 geography = geography::Point(@lat2, @lon2, 4326);

    -- STDistance returns meters; divide by 1609.344 to get miles
    RETURN @g1.STDistance(@g2) / 1609.344;
END;
GO
*/