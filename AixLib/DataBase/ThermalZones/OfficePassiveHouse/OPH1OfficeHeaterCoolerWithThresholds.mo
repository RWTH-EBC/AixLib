within AixLib.DataBase.ThermalZones.OfficePassiveHouse;
record OPH1OfficeHeaterCoolerWithThresholds "Office zone of office building with ideal heater and cooler"
  extends AixLib.DataBase.ThermalZones.ZoneBaseRecord(
    tauTraHea=300,
    FraRadHea=0.35,
    use_damTra=true,
    use_fraRad=true,
    withIdealThresholds=true,
    T_start=293.15,
    VAir=6700.0,
    AZone=1675.0,
    hRad=5,
    lat=0.87266462599716,
    nOrientations=5,
    AWin={108.5,19.0,108.5,19.0,0},
    ATransparent={108.5,19.0,108.5,19.0,0},
    hConWin=2.7,
    RWin=0.017727777777,
    gWin=0.78,
    UWin=2.1,
    ratioWinConRad=0.09,
    AExt={244.12,416.33,244.12,416.33,208.16},
    hConExt=2.19,
    nExt=1,
    RExt={1.4142107968e-05},
    RExtRem=0.000380773816236,
    CExt={492976267.489},
    AInt=5862.5,
    hConInt=2.27,
    nInt=1,
    RInt={1.13047235829e-05},
    CInt={1402628013.98},
    AFloor=0,
    hConFloor=0,
    nFloor=1,
    RFloor={0.001},
    RFloorRem=0.001,
    CFloor={0.001},
    ARoof=0,
    hConRoof=0,
    nRoof=1,
    RRoof={0.001},
    RRoofRem=0.001,
    CRoof={0.001},
    nOrientationsRoof=1,
    tiltRoof={0},
    aziRoof={0},
    wfRoof={1},
    aRoof=0.7,
    aExt=0.7,
    TSoil=283.15,
    hConWallOut=20.0,
    hRadWall=5,
    hConWinOut=20.0,
    hConRoofOut=20,
    hRadRoof=5,
    tiltExtWalls={1.5707963267949,1.5707963267949,1.5707963267949,
        1.5707963267949,0},
    aziExtWalls={0,1.5707963267949,3.1415926535898,4.7123889803847,0},
    wfWall={0.2,0.2,0.2,0.2,0.1},
    wfWin={0.25,0.25,0.25,0.25,0},
    wfGro=0.1,
    specificPeople=1/14,
    activityDegree=1.2,
    fixedHeatFlowRatePersons=70,
    ratioConvectiveHeatPeople=0.5,
    internalGainsMoistureNoPeople=0.5,
    internalGainsMachinesSpecific=7.0,
    ratioConvectiveHeatMachines=0.6,
    lightingPowerSpecific=5,
    ratioConvectiveHeatLighting=0.6,
    useConstantACHrate=false,
    baseACH=0.2,
    maxUserACH=1,
    maxOverheatingACH={3.0,2.0},
    maxSummerACH={1.0,273.15 + 10,273.15 + 17},
    winterReduction={0.2,273.15,273.15 + 10},
    withAHU=true,
    minAHU=0,
    maxAHU=12,
    maxIrr={100,100,100,100,0},
    shadingFactor={0.7,0.7,0.7,0.7,0},
    hHeat=167500,
    lHeat=0,
    KRHeat=1000,
    TNHeat=1,
    HeaterOn=true,
    hCool=0,
    lCool=-167500,
    heaLoadFacOut=0,
    heaLoadFacGrd=0,
    KRCool=1000,
    TNCool=1,
    CoolerOn=true,
    TThresholdHeater=273.15 + 15,
    TThresholdCooler=273.15 + 20);

  annotation (Documentation(revisions="<html><ul>
  <li>January, 2026, by Jonatan Höpp:<br/>
    Implemented as variant of
    <a href=\"modelica://AixLib.DataBase.ThermalZones.OfficePassiveHouse.OPH_1_Office\">
    AixLib.DataBase.ThermalZones.OfficePassiveHouse.OPH_1_Office</a>
    with ideal heater and cooler with thresholds, damped heat transfer,
    radiative heat fraction and AHU.
  </li>
  <li>May 5, 2023, by Philip Groesdonk:<br/>
    Additional soil temperature and neighboured zone border parameters.
  </li>
  <li>November 27, 2019, by David Jansen:<br/>
    Integrate threshold for heater and cooler.
  </li>
  <li>February 28, 2019, by Niklas Huelsenbeck, dja, mre:<br/>
    Adapting nrPeople and nrPeopleMachines to area specific approach
  </li>
  <li>September 27, 2016, by Moritz Lauster:<br/>
    Reimplementation.
  </li>
  <li>June, 2015, by Moritz Lauster:<br/>
    Implemented.
  </li>
</ul>
</html>", info="<html>
<p>
  Zone \"Office\" of an example building according to an office
  building with passive house standard. The building is divided in six
  zones, this is a typical zoning for an office building.
</p>
<p>
  In contrast to
  <a href=\"modelica://AixLib.DataBase.ThermalZones.OfficePassiveHouse.OPH_1_Office\">
  AixLib.DataBase.ThermalZones.OfficePassiveHouse.OPH_1_Office</a>,
  this record activates
</p>
<ul>
  <li>the ideal heater and cooler with threshold temperatures
  (<code>withIdealThresholds=true</code>; heating below
  <code>TThresholdHeater</code> = 15 &deg;C, cooling above
  <code>TThresholdCooler</code> = 20 &deg;C outdoor air temperature),
  </li>
  <li>the damped heat transfer of the heater and cooler
  (<code>use_damTra=true</code>, <code>tauTraHea</code> = 300 s),
  </li>
  <li>the split of the heating power into radiative and convective
  heat (<code>use_fraRad=true</code>, <code>FraRadHea</code> = 0.35),
  </li>
  <li>the mechanical ventilation via the AHU
  (<code>withAHU=true</code>, <code>maxAHU</code> = 12 m3/(h.m2)).
  </li>
</ul>
</html>"));
end OPH1OfficeHeaterCoolerWithThresholds;
