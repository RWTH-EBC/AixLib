within AixLib.Utilities.Sources.HeaterCooler;
model HeaterCoolerPI

  parameter Boolean recOrSep = false "Use record or separate parameters" annotation(choices(choice =  false
      "Separate",choice = true "Record",radioButtons = true));

  parameter Boolean Heater_on = true "Activates the heater" annotation(Dialog(tab = "Heater",enable=not recOrSep));
  parameter Real h_heater = 0 "Upper limit controller output of the heater" annotation(Dialog(tab="Heater", group="Controller",enable=not recOrSep));
  parameter Real l_heater = 0 "Lower limit controller output of the heater" annotation(Dialog(tab="Heater", group="Controller",enable=not recOrSep));
  parameter Real KR_heater = 1000 "Gain of the heating controller" annotation(Dialog(tab = "Heater", group="Controller",enable=not recOrSep));
  parameter Modelica.Units.SI.Time TN_heater = 1 "Time constant of the heating controller" annotation (Dialog(tab="Heater",group="Controller",enable=not recOrSep));
  parameter Real fraRadHea = 0 "Fraction of heating power to radiation" annotation(Dialog(tab = "Heater", group="Transfer system",enable=not recOrSep));
  parameter Real gainTraHea = 1 "Gain of PT1 for damped heating transfer" annotation(Dialog(tab="Heater", group="Transfer system", enable=not recOrSep));
  parameter Modelica.Units.SI.Time tauTraHea = 1 "Time constant of PT1 for damped heating transfer" annotation (Dialog(tab="Heater", group = "Transfer system", enable=not recOrSep));

  parameter Boolean Cooler_on = true "Activates the cooler" annotation(Dialog(tab = "Cooler",enable=not recOrSep));
  parameter Real h_cooler = 0 "Upper limit controller output of the cooler"
                                                                           annotation(Dialog(tab = "Cooler", group = "Controller",enable=not recOrSep));
  parameter Real l_cooler = 0 "Lower limit controller output of the cooler"
                                                                           annotation(Dialog(tab = "Cooler", group = "Controller",enable=not recOrSep));
  parameter Real KR_cooler = 1000 "Gain of the cooling controller"
                                                                  annotation(Dialog(tab = "Cooler", group = "Controller",enable=not recOrSep));
  parameter Modelica.Units.SI.Time TN_cooler = 1 "Time constant of the cooling controller" annotation (Dialog(tab="Cooler",group="Controller",enable=not recOrSep));
  parameter Real fraRadCoo = 0 "Fraction of cooling power to radiation" annotation(Dialog(tab="Cooler", group="Transfer system", enable=not recOrSep));
  parameter Real gainTraCoo = 1 "Gain of PT1 for damped cooling transfer" annotation(Dialog(tab = "Cooler", group = "Transfer system", enable=not recOrSep));
  parameter Modelica.Units.SI.Time tauTraCoo = 1 "Time constant of PT1 for damped cooling transfer" annotation (Dialog(tab="Cooler", group = "Transfer system", enable=not recOrSep));

  parameter AixLib.DataBase.ThermalZones.ZoneBaseRecord zoneParam
    = AixLib.DataBase.ThermalZones.ZoneRecordDummy() "Zone definition"
                                                                      annotation(choicesAllMatching=true,Dialog(enable=recOrSep));

  Modelica.Thermal.HeatTransfer.Interfaces.HeatPort_a heatCoolRoom
    "Heat port to thermal zone"
                               annotation(Placement(transformation(extent={{80,-50},
            {100,-30}}), iconTransformation(extent={{80,-50},{100,-30}})));
  AixLib.Controls.Continuous.PITemp pITempCool(
    rangeSwitch=false,
    h=if not recOrSep then h_cooler else zoneParam.hCool,
    l=if not recOrSep then l_cooler else zoneParam.lCool,
    KR=if not recOrSep then KR_cooler else zoneParam.KRCool,
    TN=if not recOrSep then TN_cooler else zoneParam.TNCool)
    if ((recOrSep and zoneParam.CoolerOn) or (not recOrSep and Cooler_on))
    "PI control for cooler"
    annotation (Placement(transformation(extent={{-20,-10},{0,-30}})));
  Modelica.Thermal.HeatTransfer.Sources.PrescribedHeatFlow heaCon
    if ((recOrSep and zoneParam.HeaterOn) or (not recOrSep and Heater_on))
    annotation (Placement(transformation(
        extent={{10,10},{-10,-10}},
        rotation=180,
        origin={58,80})));
  AixLib.Controls.Continuous.PITemp pITempHeat(
    rangeSwitch=false,
    h=if not recOrSep then h_heater else zoneParam.hHeat,
    l=if not recOrSep then l_heater else zoneParam.lHeat,
    KR=if not recOrSep then KR_heater else zoneParam.KRHeat,
    TN=if not recOrSep then TN_heater else zoneParam.TNHeat)
    if ((recOrSep and zoneParam.HeaterOn) or (not recOrSep and Heater_on))
    "PI control for heater"
    annotation (Placement(transformation(extent={{-20,10},{0,30}})));
  Modelica.Blocks.Interfaces.RealOutput heatingPower(
   final quantity="HeatFlowRate",
   final unit="W") if ((recOrSep and zoneParam.HeaterOn) or (not recOrSep and
    Heater_on))    "Power for heating"
    annotation (Placement(transformation(extent={{80,20},{120,60}}),
        iconTransformation(extent={{80,20},{120,60}})));
  Modelica.Blocks.Interfaces.RealOutput coolingPower(
   final quantity="HeatFlowRate",
   final unit="W") if ((recOrSep and zoneParam.CoolerOn) or (not recOrSep and
    Cooler_on))    "Power for cooling"
    annotation (Placement(transformation(extent={{80,-26},{120,14}}),
        iconTransformation(extent={{80,-26},{120,14}})));
  Modelica.Thermal.HeatTransfer.Interfaces.HeatPort_a heaPorRad
    "Heat port to thermal zone" annotation (Placement(transformation(extent={{80,
            -80},{100,-60}}), iconTransformation(extent={{80,-100},{100,-80}})));
  Modelica.Blocks.Math.Gain gainRad(k=fraRadHeaAct)
    if ((recOrSep and zoneParam.HeaterOn) or (not recOrSep and Heater_on))
    annotation (Placement(transformation(extent={{20,40},{40,60}})));
  Modelica.Blocks.Math.Gain gainCon(k=1 - fraRadHeaAct)
    if ((recOrSep and zoneParam.HeaterOn) or (not recOrSep and Heater_on))
    annotation (Placement(transformation(extent={{20,70},{40,90}})));
  Modelica.Thermal.HeatTransfer.Sources.PrescribedHeatFlow heaRad
    if ((recOrSep and zoneParam.HeaterOn) or (not recOrSep and Heater_on))
    annotation (Placement(transformation(
        extent={{10,10},{-10,-10}},
        rotation=180,
        origin={58,50})));
  Modelica.Thermal.HeatTransfer.Sources.PrescribedHeatFlow cooCon
    if ((recOrSep and zoneParam.CoolerOn) or (not recOrSep and Cooler_on))
    annotation (Placement(transformation(
        extent={{10,10},{-10,-10}},
        rotation=180,
        origin={58,-62})));
  Modelica.Blocks.Math.Gain gainCooRad(k=fraRadCooAct)
    if ((recOrSep and zoneParam.CoolerOn) or (not recOrSep and Cooler_on))
    annotation (Placement(transformation(extent={{20,-102},{40,-82}})));
  Modelica.Blocks.Math.Gain gainCooCon(k=1 - fraRadCooAct)
    if ((recOrSep and zoneParam.CoolerOn) or (not recOrSep and Cooler_on))
    annotation (Placement(transformation(extent={{20,-72},{40,-52}})));
  Modelica.Thermal.HeatTransfer.Sources.PrescribedHeatFlow cooRad
    if ((recOrSep and zoneParam.CoolerOn) or (not recOrSep and Cooler_on))
    annotation (Placement(transformation(
        extent={{10,10},{-10,-10}},
        rotation=180,
        origin={58,-92})));
  parameter Boolean staOrDyn = true "Static or dynamic activation of heater" annotation(choices(choice = true "Static", choice =  false "Dynamic",
                  radioButtons = true));
  Modelica.Blocks.Interfaces.RealInput setPointCool(
    final quantity="ThermodynamicTemperature",
    final unit="K",
    displayUnit="degC") if ((recOrSep and zoneParam.CoolerOn) or (not recOrSep
     and Cooler_on))    annotation (
      Placement(transformation(extent={{-120,-60},{-80,-20}}),
        iconTransformation(
        extent={{-20,-20},{20,20}},
        rotation=90,
        origin={-24,-72})));
  Modelica.Blocks.Interfaces.RealInput setPointHeat(
    final quantity="ThermodynamicTemperature",
    final unit="K",
    displayUnit="degC") if ((recOrSep and zoneParam.HeaterOn) or (not recOrSep
     and Heater_on))    annotation (
      Placement(transformation(extent={{-120,20},{-80,60}}), iconTransformation(
        extent={{-20,-20},{20,20}},
        rotation=90,
        origin={22,-72})));
  Modelica.Blocks.Sources.BooleanExpression booleanExpressionHeater(y=if not
        recOrSep then Heater_on else zoneParam.HeaterOn) if staOrDyn annotation (Placement(transformation(extent={{-52,14},{-33,30}})));
  Modelica.Blocks.Sources.BooleanExpression booleanExpressionCooler(y=if not
        recOrSep then Cooler_on else zoneParam.CoolerOn) if staOrDyn annotation (Placement(transformation(extent={{-52,-30},{-32,-14}})));
  Modelica.Blocks.Interfaces.BooleanInput heaterActive if not staOrDyn
    "Switches controller on and off" annotation (Placement(transformation(extent=
           {{-120,-6},{-80,34}}), iconTransformation(
        extent={{-20,-20},{20,20}},
        rotation=90,
        origin={68,-72})));
  Modelica.Blocks.Interfaces.BooleanInput coolerActive if not staOrDyn
    "Switches controller on and off" annotation (Placement(transformation(extent=
           {{-120,-34},{-80,6}}), iconTransformation(
        extent={{-20,-20},{20,20}},
        rotation=90,
        origin={-70,-72})));


protected
  final parameter Real fraRadHeaAct=if not recOrSep then fraRadHea
    elseif zoneParam.use_fraRad then zoneParam.FraRadHea else 0
    "Fraction of heating power to radiation that is actually used";
  final parameter Real fraRadCooAct=if not recOrSep then fraRadCoo
    elseif zoneParam.use_fraRad then zoneParam.FraRadCoo else 0
    "Fraction of cooling power to radiation that is actually used";
  final parameter Boolean use_damTraAct=not recOrSep or zoneParam.use_damTra
    "True if damped heat transfer is actually used";

  Modelica.Blocks.Continuous.FirstOrder firOrdCoo(
    k=if not recOrSep then gainTraCoo else zoneParam.gainTraCoo,
    T=if not recOrSep then tauTraCoo else zoneParam.tauTraCoo,
    initType=Modelica.Blocks.Types.Init.InitialState)
      if use_damTraAct and ((recOrSep and zoneParam.CoolerOn) or (not recOrSep and Cooler_on))
    "Emulates the delayed cooling flow into the building due to thermal activated building systems"
    annotation (Placement(transformation(extent={{-16,-82},{4,-62}})));
  Modelica.Blocks.Continuous.FirstOrder firOrdHea(
    k=if not recOrSep then gainTraHea else zoneParam.gainTraHea,
    T=if not recOrSep then tauTraHea else zoneParam.tauTraHea,
    initType=Modelica.Blocks.Types.Init.InitialState)
      if use_damTraAct and ((recOrSep and zoneParam.HeaterOn) or (not recOrSep and Heater_on))
    "Emulates the delayed heat flow into the building due to thermal activated building systems"
    annotation (Placement(transformation(extent={{-20,58},{0,78}})));
  Modelica.Blocks.Routing.RealPassThrough pasThrCoo
    if not use_damTraAct and ((recOrSep and zoneParam.CoolerOn) or (not recOrSep and Cooler_on))
    "Undamped cooling transfer"
    annotation (Placement(transformation(extent={{-16,-100},{0,-84}})));
  Modelica.Blocks.Routing.RealPassThrough pasThrHea
    if not use_damTraAct and ((recOrSep and zoneParam.HeaterOn) or (not recOrSep and Heater_on))
    "Undamped heating transfer"
    annotation (Placement(transformation(extent={{-20,82},{-4,98}})));

equation

  connect(heaCon.port, heatCoolRoom) annotation (Line(
      points={{68,80},{90,80},{90,-40}},
      color={191,0,0},
      smooth=Smooth.None));
  connect(pITempHeat.heatPort, heatCoolRoom) annotation (Line(
      points={{-16,11},{-16,-40},{90,-40}},
      color={191,0,0},
      smooth=Smooth.None));
  connect(pITempCool.heatPort, heatCoolRoom) annotation (Line(
      points={{-16,-11},{-16,-40},{90,-40}},
      color={191,0,0},
      smooth=Smooth.None));
  connect(pITempCool.y, coolingPower) annotation (Line(points={{-1,-20},{74,-20},
          {74,-6},{100,-6}}, color={0,0,127}));
  connect(pITempHeat.y, heatingPower) annotation (Line(points={{-1,20},{74,20},{
          74,40},{100,40}}, color={0,0,127}));
  connect(gainCon.y, heaCon.Q_flow)
    annotation (Line(points={{41,80},{48,80}}, color={0,0,127}));
  connect(gainRad.y, heaRad.Q_flow)
    annotation (Line(points={{41,50},{48,50}}, color={0,0,127}));
  connect(heaRad.port, heaPorRad) annotation (Line(points={{68,50},{74,50},{74,42},
          {76,42},{76,-70},{90,-70}}, color={191,0,0}));
  connect(gainCooCon.y, cooCon.Q_flow)
    annotation (Line(points={{41,-62},{48,-62}}, color={0,0,127}));
  connect(gainCooRad.y, cooRad.Q_flow)
    annotation (Line(points={{41,-92},{48,-92}}, color={0,0,127}));
  connect(cooRad.port, heaPorRad) annotation (Line(points={{68,-92},{74,-92},{74,
          -70},{90,-70}}, color={191,0,0}));
  connect(cooCon.port, heatCoolRoom) annotation (Line(points={{68,-62},{68,-40},
          {90,-40}},          color={191,0,0}));

  if staOrDyn then
    connect(booleanExpressionHeater.y, pITempHeat.onOff) annotation (Line(points={{-32.05,
          22},{-24,22},{-24,15},{-19,15}}, color={255,0,255},
        pattern=LinePattern.Dash));
    connect(booleanExpressionCooler.y, pITempCool.onOff) annotation (Line(points={{-31,
          -22},{-24,-22},{-24,-15},{-19,-15}}, color={255,0,255},
        pattern=LinePattern.Dash));
  else
    connect(heaterActive, pITempHeat.onOff) annotation (Line(points={{-100,14},{-60,
           14},{-60,15},{-19,15}}, color={255,0,255},
        pattern=LinePattern.Dash));
    connect(pITempCool.onOff, coolerActive) annotation (Line(points={{-19,-15},{-24,
          -15},{-24,-14},{-100,-14}}, color={255,0,255},
        pattern=LinePattern.Dash));
  end if;
  connect(setPointHeat, pITempHeat.setPoint)
    annotation (Line(points={{-100,40},{-18,40},{-18,29}}, color={0,0,127}));
  connect(setPointCool, pITempCool.setPoint) annotation (Line(points={{-100,-40},
          {-58,-40},{-18,-40},{-18,-29}}, color={0,0,127}));

  connect(firOrdHea.y, gainCon.u) annotation (Line(points={{1,68},{10,68},
          {10,80},{18,80}}, color={0,0,127}));
  connect(firOrdHea.y, gainRad.u)
    annotation (Line(points={{1,68},{8,68},{8,50},{18,50}}, color={0,0,127}));
  connect(pITempHeat.y, firOrdHea.u) annotation (Line(points={{-1,20},{-1,
          44},{-30,44},{-30,68},{-22,68}}, color={0,0,127}));
  connect(pITempCool.y, firOrdCoo.u) annotation (Line(points={{-1,-20},{
          2,-20},{2,-48},{-34,-48},{-34,-72},{-18,-72}}, color={0,0,127}));
  connect(firOrdCoo.y, gainCooCon.u) annotation (Line(points={{5,-72},{10,
          -72},{10,-62},{18,-62}}, color={0,0,127}));
  connect(firOrdCoo.y, gainCooRad.u) annotation (Line(points={{5,-72},{12,
          -72},{12,-84},{10,-84},{10,-92},{18,-92}}, color={0,0,127}));
  connect(pITempHeat.y, pasThrHea.u) annotation (Line(points={{-1,20},{-1,44},
          {-30,44},{-30,90},{-21.6,90}}, color={0,0,127}));
  connect(pasThrHea.y, gainCon.u) annotation (Line(points={{-3.2,90},{10,90},
          {10,80},{18,80}}, color={0,0,127}));
  connect(pasThrHea.y, gainRad.u) annotation (Line(points={{-3.2,90},{8,90},
          {8,50},{18,50}}, color={0,0,127}));
  connect(pITempCool.y, pasThrCoo.u) annotation (Line(points={{-1,-20},{2,-20},
          {2,-48},{-34,-48},{-34,-92},{-17.6,-92}}, color={0,0,127}));
  connect(pasThrCoo.y, gainCooCon.u) annotation (Line(points={{0.8,-92},{6,-92},
          {6,-62},{18,-62}}, color={0,0,127}));
  connect(pasThrCoo.y, gainCooRad.u) annotation (Line(points={{0.8,-92},{18,-92}},
          color={0,0,127}));
  annotation (Documentation(info="<html>
<p>
  This is an ideal heater and/or cooler with a PI controller. It can be
  used as a simple source for heating and cooling applications. The
  heat flow can optionally be split into a radiative and a convective
  part (<code>heaPorRad</code> and <code>heatCoolRoom</code>) and
  damped by a first order element (PT1) to consider the inert behaviour
  of the heat transfer.
</p>
<p>
  If <code>recOrSep=false</code>, the separate parameters
  <code>fraRadHea</code>, <code>fraRadCoo</code>,
  <code>gainTraHea</code>, <code>tauTraHea</code>,
  <code>gainTraCoo</code> and <code>tauTraCoo</code> are used and the
  heat transfer is always damped.
</p>
<p>
  If <code>recOrSep=true</code>, the parameters of the zone record
  <code>zoneParam</code> are used. The radiative fractions
  <code>zoneParam.FraRadHea</code> and <code>zoneParam.FraRadCoo</code>
  are only applied if <code>zoneParam.use_fraRad=true</code>, otherwise
  all power is transferred convectively. The PT1 element with
  <code>zoneParam.gainTraHea</code>, <code>zoneParam.tauTraHea</code>,
  <code>zoneParam.gainTraCoo</code> and <code>zoneParam.tauTraCoo</code>
  is only used if <code>zoneParam.use_damTra=true</code>, otherwise the
  heat transfer is undamped.
</p>
</html>", revisions="<html>
<ul>
  <li>January, 2026, by Jonatan Höpp:<br/>
    Merged the partial and non-partial ideal heater/cooler models
    (<code>PartialHeaterCooler</code>, <code>PartialHeaterCoolerPI</code>)
    into this model. It includes the basic ideal heater/cooler, the
    optional split of the heat flow into radiative and convective parts
    and the optional damped heat transfer. If <code>recOrSep=true</code>,
    the split and the damping are only used if
    <code>zoneParam.use_fraRad</code> and
    <code>zoneParam.use_damTra</code> are true, respectively.
  </li>
  <li>January 15, 2025, by Fabian Wuellhorst:<br/>
    Added option to split power into radiative and convective.
  </li>
  <li>March 20, 2020, by Philipp Mehrfeld:<br/>
    <a href=\"https://github.com/RWTH-EBC/AixLib/issues/879\">#879</a>:
    Assigned dummy record as default parameter for zoneParam.
  </li>
  <li>October, 2015, by Moritz Lauster:<br/>
    Adapted to Annex60 and restructuring, combined V1 and V2 as well as
    separate parameters and record from EBC Libs.
  </li>
  <li>June, 2014, by Moritz Lauster:<br/>
    Added some basic documentation.
  </li>
</ul>
</html>"));
end HeaterCoolerPI;
