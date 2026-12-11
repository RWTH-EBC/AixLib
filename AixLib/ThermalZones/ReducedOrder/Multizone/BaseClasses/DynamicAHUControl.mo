within AixLib.ThermalZones.ReducedOrder.Multizone.BaseClasses;
model DynamicAHUControl
  "Dynamic controller for volume flow and supply temperature of modular AHU to regulate zone temperature"
  extends Modelica.Blocks.Icons.Block;

  parameter Integer numZones = 1 "Number of zones";
  parameter AixLib.DataBase.ThermalZones.ZoneBaseRecord zoneParam[numZones]
    "Records of zones";

  // Volume flow controller
  parameter Boolean dynVFloCtrAHU=false
    "Status of dynamic AHU control depending on room temperature" annotation(Dialog(group="Volume Flow Controller"));

  parameter Real gainVFloHeaMax = 2
    "Maximum volume flow gain for further heating power" annotation(Dialog(group="Volume Flow Controller", enable=dynVFloCtrAHU));
  parameter Real gainVFloCooMax = 2
    "Maximum volume flow gain for further cooling power" annotation(Dialog(group="Volume Flow Controller", enable=dynVFloCtrAHU));

  parameter Modelica.Units.SI.Time timIntHeaVFlo = 300
    "Time constant of heating PI controller" annotation(Dialog(group="Volume Flow Controller", enable=dynVFloCtrAHU));
  parameter Modelica.Units.SI.Time timIntCooVFlo = 300
    "Time constant of cooling PI controller" annotation(Dialog(group="Volume Flow Controller", enable=dynVFloCtrAHU));

  // Supply temperature controller
  parameter Boolean dynTSupCtrAHU=false
    "Status of dynamic set Temperature control in AHU control depending on temperature in AHU after HRS" annotation(Dialog(group="Supply Temperature Controller"));

  parameter Modelica.Units.SI.TemperatureDifference dTSupBasHea = 1
    "Base air supply temperature increase when in heating mode" annotation(Dialog(group="Supply Temperature Controller", enable=dynTSupCtrAHU));
  parameter Modelica.Units.SI.TemperatureDifference dTSupBasCoo = 1
    "Base air supply temperature decrease when in cooling mode" annotation(Dialog(group="Supply Temperature Controller", enable=dynTSupCtrAHU));
  parameter Modelica.Units.SI.TemperatureDifference dTSupHeaMax = 5
    "Maximum temperature difference of T_SUP for further heating power" annotation(Dialog(group="Supply Temperature Controller", enable=dynTSupCtrAHU));
  parameter Modelica.Units.SI.TemperatureDifference dTSupCooMax = 5
    "Maximum temperature difference of T_SUP for further cooling power" annotation(Dialog(group="Supply Temperature Controller", enable=dynTSupCtrAHU));

  parameter Modelica.Units.SI.Time timIntHeaTSup = 3600
  "Time constant of heating PI controller" annotation(Dialog(group="Supply Temperature Controller", enable=dynTSupCtrAHU));
  parameter Modelica.Units.SI.Time timIntCooTSup = 3600
  "Time constant of cooling PI controller" annotation(Dialog(group="Supply Temperature Controller", enable=dynTSupCtrAHU));

  // Temperature thresholds
  parameter Modelica.Units.SI.Temperature TThrHeaAHU=290.15
    "Temperature after HRS in AHU above which there is no AHU heating for temperature reasons (humidification/dehumidification still possible)"
    annotation (Dialog(enable=dynTSupCtrAHU or dynVFloCtrAHU));
  parameter Modelica.Units.SI.Temperature TThrCooAHU=294.15
    "Temperature after HRS in AHU below which there is no AHU cooling for temperature reasons (humidification/dehumidification still possible)"
    annotation (Dialog(enable=dynTSupCtrAHU or dynVFloCtrAHU));

  Modelica.Blocks.Interfaces.RealOutput TSetAHU(
    final quantity="ThermodynamicTemperature",
    final unit="K",
    displayUnit="degC",
    min=0) "Adjusted set temperature of AHU supply air"
    annotation (Placement(transformation(extent={{-100,40},{-140,80}}),
        iconTransformation(extent={{-100,40},{-140,80}})));
  Modelica.Blocks.Interfaces.RealInput uAHU[4]
    "Original AHU set values, see input AHU of MultizoneEquipped"
    annotation (Placement(
        transformation(
        extent={{20,20},{-20,-20}},
        rotation=0,
        origin={120,50}), iconTransformation(
        extent={{-20,-20},{20,20}},
        rotation=180,
        origin={120,60})));

  Modelica.Blocks.Interfaces.RealInput TSetCool[numZones](
    each final quantity="ThermodynamicTemperature",
    each final unit="K",
    each displayUnit="degC",
    each min=0) "Set temperatures for cooling of zones"
                                                    annotation (Placement(
        transformation(
        extent={{20,20},{-20,-20}},
        rotation=270,
        origin={-30,-120}), iconTransformation(
        extent={{20,-20},{-20,20}},
        rotation=270,
        origin={-40,-120})));
  Modelica.Blocks.Interfaces.RealInput TSetHeat[numZones](
    each final quantity="ThermodynamicTemperature",
    each final unit="K",
    each displayUnit="degC",
    each min=0) "Set temperatures for heating of zones"
                                                    annotation (Placement(
        transformation(
        extent={{20,20},{-20,-20}},
        rotation=270,
        origin={30,-120}), iconTransformation(
        extent={{20,-20},{-20,20}},
        rotation=270,
        origin={40,-120})));
  AixLib.ThermalZones.ReducedOrder.Multizone.BaseClasses.DynamicAHUTSupControl dynTSupCtr(
    numZones=numZones,
    zoneParam=zoneParam,
    dynTSupCtrAHU=dynTSupCtrAHU,
    timIntHea=timIntHeaTSup,
    timIntCoo=timIntCooTSup,
    dTSupBasHea=dTSupBasHea,
    dTSupBasCoo=dTSupBasCoo,
    dTSupCooMax=dTSupCooMax,
    dTSupHeaMax=dTSupHeaMax,
    TThrHeaAHU=TThrHeaAHU,
    TThrCooAHU=TThrCooAHU)
    "Dynamic control of supply temperature"
    annotation (Placement(transformation(extent={{-20,20},{22,62}})));
  AixLib.ThermalZones.ReducedOrder.Multizone.BaseClasses.DynamicAHUVFlowControl dynVFloCtr(
    numZones=numZones,
    zoneParam=zoneParam,
    dynVFloCtrAHU=dynVFloCtrAHU,
    timIntHea=timIntHeaVFlo,
    timIntCoo=timIntCooVFlo,
    gainVFloHeaMax=gainVFloHeaMax,
    gainVFloCooMax=gainVFloCooMax,
    TThrHeaAHU=TThrHeaAHU,
    TThrCooAHU=TThrCooAHU)
    "Dynamic control of volume flow"
    annotation (Placement(transformation(extent={{-20,-60},{20,-20}})));
  Modelica.Blocks.Interfaces.RealOutput VSetAHU_flow[numZones]
    "Adjusted relative set volume flow of AHU per zone"
    annotation (
      Placement(transformation(extent={{-100,-60},{-140,-20}}),
        iconTransformation(extent={{-100,-80},{-140,-40}})));
  Modelica.Blocks.Interfaces.RealInput TMea[numZones](
    each final quantity="ThermodynamicTemperature",
    each final unit="K",
    each displayUnit="degC",
    each min=0) "Measured air temperatures of zones"
                annotation (Placement(transformation(
        extent={{20,20},{-20,-20}},
        rotation=0,
        origin={120,-44}), iconTransformation(
        extent={{-20,-20},{20,20}},
        rotation=180,
        origin={120,-48})));

equation

  connect(dynTSupCtr.TSetAHUOut, TSetAHU) annotation
    (Line(points={{-24.2,41},{-96,41},{-96,60},{-120,60}}, color={0,0,127}));
  connect(dynVFloCtr.VSetAHU_flow, VSetAHU_flow)
    annotation (Line(points={{-24,-40},{-120,-40}}, color={0,0,127}));
  connect(TSetHeat, dynVFloCtr.TSetHeat) annotation (Line(
        points={{30,-120},{30,-74},{8,-74},{8,-64}}, color={0,0,127}));
  connect(TSetCool, dynVFloCtr.TSetCool) annotation (Line(
        points={{-30,-120},{-30,-74},{-8,-74},{-8,-64}}, color={0,0,127}));
  connect(TSetCool, dynTSupCtr.TSetCool) annotation (Line(
        points={{-30,-120},{-30,-48},{-32,-48},{-32,6},{-7.4,6},{-7.4,15.8}},
        color={0,0,127}));
  connect(uAHU[1], dynTSupCtr.TSetAHUIn) annotation (
      Line(points={{120,42.5},{114,42.5},{114,42},{116,42},{116,53.6},{26.2,53.6}},
        color={0,0,127}));
  connect(uAHU[4], dynVFloCtr.VAHUIn_flow) annotation (Line(
        points={{120,57.5},{120,58},{118,58},{118,54},{40,54},{40,-28},{24,-28}},
                                                                         color={
          0,0,127}));
  connect(TSetHeat, dynTSupCtr.TSetHeat) annotation (Line(
        points={{30,-120},{30,-74},{46,-74},{46,8},{9.4,8},{9.4,15.8}}, color={0,
          0,127}));
  connect(TMea, dynTSupCtr.TMea) annotation (Line(
        points={{120,-44},{56,-44},{56,30},{42,30},{42,30.92},{26.2,30.92}},
        color={0,0,127}));
  connect(TMea, dynVFloCtr.TMea) annotation (Line(
        points={{120,-44},{56,-44},{56,-52},{23.6,-52}},
                                                       color={0,0,127}));
  annotation (Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
    <p>Model that combines dynamic volume flow and air supply temperature control
    of the air handling unit in <a href=\"AixLib.ThermalZones.ReducedOrder.Multizone.MultizoneEquipped\">AixLib.ThermalZones.ReducedOrder.Multizone.MultizoneEquipped</a>.</p>
</html>", revisions="<html>
<ul>
<li>January, 2026 by Jonatan Höpp:<br/>
    First Implementation.
  </li>
</ul>
</html>"));
end DynamicAHUControl;
