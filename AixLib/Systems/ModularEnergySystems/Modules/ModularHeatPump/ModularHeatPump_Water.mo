within AixLib.Systems.ModularEnergySystems.Modules.ModularHeatPump;
model ModularHeatPump_Water

   extends AixLib.Fluid.Interfaces.PartialTwoPortInterface(redeclare package
      Medium = AixLib.Media.Water, m_flow_nominal=QNom/MediumCon.cp_const/DeltaTCon);



  replaceable package Medium_eva = AixLib.Media.Water
  constrainedby Modelica.Media.Interfaces.PartialMedium
  "Medium heat source (evaporator)"
  annotation (choices(
    choice(redeclare package Medium_eva = AixLib.Media.Water "Water"),
    choice(redeclare package Medium_eva =
      AixLib.Media.Antifreeze.PropyleneGlycolWater(property_T=293.15, X_a=0.40)
      "Propylene glycol water, 40% mass fraction")));


  parameter Modelica.Units.SI.Temperature THotDes=313.15 "Design temperature of THot"
   annotation (Evaluate=false,Dialog(group="Design condition"));
  parameter Modelica.Units.SI.Temperature TSourceDes=278.15 "Design temperature of heat source"
   annotation (Evaluate=false,Dialog(group="Design condition"));
  parameter Modelica.Units.SI.HeatFlowRate QDes=150000 "Design heat flow rate of heat pump"
   annotation (Evaluate=false,Dialog(group="Design condition"));

     parameter Modelica.Units.SI.HeatFlowRate QNom=150000 "Nominal heat flow rate"
   annotation (Evaluate=false,Dialog(group="Design condition"));
  parameter Modelica.Units.SI.TemperatureDifference DeltaTCon=5 "Temperature difference heat sink condenser"
   annotation (Evaluate=false,Dialog(tab="Advanced",group="General machine information"));

    parameter Modelica.Units.SI.Temperature TCon_start=293.15 "Initial temperature condenser"
    annotation (Dialog(tab="Advanced"));

    parameter Boolean TSourceInternal=true
                                          "Use internal TSource?"
    annotation (choices(checkBox=true), Dialog(descriptionLabel=true, tab="Advanced",group="General machine information"));
      parameter Modelica.Units.SI.Temperature TSource=TSourceDes "Temperature of heat source"
   annotation (Dialog(enable=TSourceInternal,tab="Advanced",group="General machine information"));


parameter Modelica.Units.SI.Pressure dpExternal=0               "Additional system pressure difference";

parameter Modelica.Units.SI.Pressure dpInternal(displayUnit="Pa")=10000
                                                     "Pressure difference condenser";

package MediumCon = AixLib.Media.Water "Medium heat sink";

 AixLib.Fluid.HeatPumps.HeatPump heatPump(
    redeclare package Medium_con =
        AixLib.Media.Water,
    redeclare package Medium_eva = Medium_eva,
    refIneFre_constant=0.02,
    nthOrder=3,
    final useBusConnectorOnly=true,
    mFlow_conNominal=m_flow_nominal,
    VCon=max(QNom/1000/1000*0.1 + 0.005, 0.003),
    mFlow_evaNominal=max(0.00004*QDes - 0.3177, 0.3),
    VEva=max(0.0000001*QDes - 0.0075, 0.003),
    TCon_start=TCon_start - 5,
    TEva_start=TSourceDes,
    redeclare model PerDataMainHP = PerDataMainHP,
    use_non_manufacturer=false,
    final use_rev=false,
    use_autoCalc=false,
    Q_useNominal=QDes,
    use_refIne=false,
    dpCon_nominal=dpInternal,
    use_conCap=false,
    dpEva_nominal=25000,
    use_evaCap=false,
    tauSenT=1,
    transferHeat=false,
    allowFlowReversalEva=false,
    allowFlowReversalCon=true,
    initType=Modelica.Blocks.Types.Init.SteadyState,
    massDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial,
    energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial,
    show_TPort=false,
    THotMax=363.15,
    THotNom=THotDes,
    TSourceNom=TSourceDes,
    QNom=QDes,
    DeltaTCon=DeltaTCon,
    DeltaTEvap=DeltaTEvap,
    TSource=TSourceDes,
    TSourceInternal=TSourceInternal,
    FreDep=FreDep,
    eta_carnot=eta_carnot)
    annotation (Placement(transformation(extent={{-6,-18},{14,6}})));

  Fluid.Sensors.MassFlowRate        senMasFloHP(redeclare package Medium =
        Media.Water)        annotation (Placement(transformation(
        extent={{8,8},{-8,-8}},
        rotation=180,
        origin={32,0})));
  AixLib.Controls.Interfaces.VapourCompressionMachineControlBus sigBus annotation (
      Placement(transformation(extent={{-14,84},{16,118}}),
        iconTransformation(extent={{-108,-52},{-90,-26}})));
  Fluid.Movers.SpeedControlled_y fan(
    redeclare package Medium = AixLib.Media.Water,
    energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial,
    T_start=THotDes,
    allowFlowReversal=true,
    redeclare AixLib.Fluid.Movers.Data.Pumps.Wilo.Stratos25slash1to4 per(
        pressure(V_flow={0,heatPump.con.m_flow_nominal/1000,heatPump.con.m_flow_nominal
            /1000/0.2}, dp={(dpInternal + dpExternal)/0.2,(dpInternal +
            dpExternal),0})),
    inputType=AixLib.Fluid.Types.InputType.Continuous,
    addPowerToMedium=false,
    use_inputFilter=false,
    riseTime=1,
    init=Modelica.Blocks.Types.Init.SteadyState,
    y_start=1)
    annotation (Placement(transformation(extent={{-52,-10},{-32,10}})));

  Modelica.Blocks.Sources.RealExpression zero3(y=1)
    annotation (Placement(transformation(extent={{-88,94},{-60,112}})));

  Modelica.Blocks.Sources.BooleanExpression mode(y=true)
    annotation (Placement(transformation(extent={{84,88},{48,114}})));
  BaseClasses.HeatPump_Sources.Liquid heatSource(
    redeclare package Medium_eva = Medium_eva,
    TSourceNom=TSourceDes,
    TSourceInternal=TSourceInternal,
    TSource=TSource)
    "Liquid heat source"
    annotation (Placement(transformation(extent={{-10,-56},{10,-36}})));
  replaceable model PerDataMainHP =
      AixLib.DataBase.HeatPump.PerformanceData.WSHP_Wamak_R134a
                                                           constrainedby
    DataBase.HeatPump.PerformanceData.BaseClasses.PartialPerformanceData
    annotation (choicesAllMatching=true);
  parameter Boolean FreDep=true "COP=f(compressor frequency)?";
  parameter Real eta_carnot=0.405;
  Modelica.Blocks.Continuous.Integrator integrator
    annotation (Placement(transformation(extent={{44,52},{64,72}})));
  Modelica.Blocks.Math.Gain gain
    annotation (Placement(transformation(extent={{40,120},{60,140}})));
  Modelica.Blocks.Continuous.Integrator integrator1
    annotation (Placement(transformation(extent={{40,160},{60,180}})));
  Modelica.Blocks.Math.Gain gain1
    annotation (Placement(transformation(extent={{40,200},{60,220}})));
protected
 parameter Modelica.Units.SI.TemperatureDifference DeltaTEvap=7 "Temperature difference heat source evaporator"
   annotation (Dialog(tab="Advanced",group="General machine information"));


equation

  connect(port_a, port_a)
    annotation (Line(points={{-100,0},{-100,0}}, color={0,127,255}));
  connect(sigBus, heatPump.sigBus) annotation (Line(
      points={{1,101},{1,52},{-22,52},{-22,-9.9},{-5.9,-9.9}},
      color={255,204,51},
      thickness=0.5), Text(
      string="%first",
      index=-1,
      extent={{-6,3},{-6,3}},
      horizontalAlignment=TextAlignment.Right));
  connect(fan.port_b, heatPump.port_a1) annotation (Line(points={{-32,0},{-6,0}},
                                color={0,127,255}));
  connect(heatPump.port_b1, senMasFloHP.port_a)
    annotation (Line(points={{14,0},{19,0},{19,8.88178e-16},{24,8.88178e-16}},
                                             color={0,127,255}));
  connect(port_a, fan.port_a)
    annotation (Line(points={{-100,0},{-52,0}}, color={0,127,255}));
  connect(senMasFloHP.port_b, port_b)
    annotation (Line(points={{40,0},{100,0}}, color={0,127,255}));
  connect(sigBus.mFlowSet, fan.y) annotation (Line(
      points={{1.075,101.085},{1.075,28},{-42,28},{-42,12}},
      color={255,204,51},
      thickness=0.5), Text(
      string="%first",
      index=-1,
      extent={{-3,6},{-3,6}},
      horizontalAlignment=TextAlignment.Right));
  connect(zero3.y, sigBus.iceFacMea) annotation (Line(points={{-58.6,103},{
          1.075,103},{1.075,101.085}}, color={0,0,127}), Text(
      string="%second",
      index=1,
      extent={{6,3},{6,3}},
      horizontalAlignment=TextAlignment.Left));
  connect(mode.y, sigBus.modeSet) annotation (Line(points={{46.2,101},{34,101},
          {34,102},{18,102},{18,101.085},{1.075,101.085}},
                                        color={255,0,255}), Text(
      string="%second",
      index=1,
      extent={{-6,3},{-6,3}},
      horizontalAlignment=TextAlignment.Right));
  connect(sigBus, heatSource.sigBus) annotation (Line(
      points={{1,101},{1,30},{60,30},{60,-35.7},{0.1,-35.7}},
      color={255,204,51},
      thickness=0.5), Text(
      string="%first",
      index=-1,
      extent={{6,3},{6,3}},
      horizontalAlignment=TextAlignment.Left));
  connect(heatPump.port_a2, heatSource.port_b)
    annotation (Line(points={{14,-12},{14,-46},{10,-46}}, color={0,127,255}));
  connect(heatPump.port_b2, heatSource.port_a) annotation (Line(points={{-6,-12},
          {-16,-12},{-16,-46},{-10,-46}},         color={0,127,255}));
  connect(sigBus.PelMea, integrator.u) annotation (Line(
      points={{1.075,101.085},{1.075,62},{42,62}},
      color={255,204,51},
      thickness=0.5), Text(
      string="%first",
      index=-1,
      extent={{-6,3},{-6,3}},
      horizontalAlignment=TextAlignment.Right));
  connect(sigBus.PelMea, gain.u) annotation (Line(
      points={{1.075,101.085},{1.075,130},{38,130}},
      color={255,204,51},
      thickness=0.5), Text(
      string="%first",
      index=-1,
      extent={{-6,3},{-6,3}},
      horizontalAlignment=TextAlignment.Right));
  connect(sigBus.QCon, gain1.u) annotation (Line(
      points={{1.075,101.085},{1.075,210},{38,210}},
      color={255,204,51},
      thickness=0.5), Text(
      string="%first",
      index=-1,
      extent={{-6,3},{-6,3}},
      horizontalAlignment=TextAlignment.Right));
  connect(sigBus.QCon, integrator1.u) annotation (Line(
      points={{1.075,101.085},{1.075,170},{38,170}},
      color={255,204,51},
      thickness=0.5), Text(
      string="%first",
      index=-1,
      extent={{-6,3},{-6,3}},
      horizontalAlignment=TextAlignment.Right));
  connect(gain.y, sigBus.PowerElec) annotation (Line(points={{61,130},{84,130},
          {84,132},{106,132},{106,101},{1,101}}, color={0,0,127}), Text(
      string="%second",
      index=1,
      extent={{6,3},{6,3}},
      horizontalAlignment=TextAlignment.Left));
  connect(integrator1.y, sigBus.EnergyHeat) annotation (Line(points={{61,170},{
          86,170},{86,164},{136,164},{136,101},{1,101}}, color={0,0,127}), Text(
      string="%second",
      index=1,
      extent={{6,3},{6,3}},
      horizontalAlignment=TextAlignment.Left));
  connect(integrator.y, sigBus.EnergyElec) annotation (Line(points={{65,62},{92,
          62},{92,64},{114,64},{114,101},{1,101}}, color={0,0,127}), Text(
      string="%second",
      index=1,
      extent={{6,3},{6,3}},
      horizontalAlignment=TextAlignment.Left));
  connect(gain1.y, sigBus.PowerHeat) annotation (Line(points={{61,210},{156,210},
          {156,101},{1,101}}, color={0,0,127}), Text(
      string="%second",
      index=1,
      extent={{6,3},{6,3}},
      horizontalAlignment=TextAlignment.Left));
  annotation (Icon(coordinateSystem(preserveAspectRatio=false), graphics={
        Rectangle(
          extent={{-17,83},{17,-83}},
          fillColor={255,0,128},
          fillPattern=FillPattern.Solid,
          lineColor={0,0,0},
          origin={1,61},
          rotation=90),
        Rectangle(
          extent={{-82,42},{84,-46}},
          lineColor={238,46,47},
          fillColor={0,0,0},
          fillPattern=FillPattern.Solid),
        Rectangle(
          extent={{-16,83},{16,-83}},
          fillColor={170,213,255},
          fillPattern=FillPattern.Solid,
          lineColor={0,0,0},
          origin={1,-64},
          rotation=90)}),                                        Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    experiment(StopTime=40000),
    Documentation(info="<html><p>
  Modular heat pump with different options
</p>
<ul>
  <li>with or without pump
  </li>
  <li>with or without an external temperature for TSource
  </li>
</ul>
<p>
  <br/>
  with different operation types:
</p>
<ul>
  <li>with a fixed THot, which is THotNom -&gt; temperature difference
  between THot and TCold is not constant
  </li>
  <li>with a fixed DeltaTCon -&gt; THot is not equal THotNom. THotNom
  is only important for nominal electrical demand
  </li>
  <li>as a high temperature heat pump, using R134a and a piston
  compressor
  </li>
  <li>as a low temperature heat pump, using R410a and a scroll
  compressor
  </li>
</ul>
<p>
  <br/>
  Concept
</p>
<p>
  <br/>
  The inner cycle of the heat pump is a Black-Box. The Black-Box uses
  4-D performance maps, which describe the COP. The maps are based on a
  given THot, TSource, DeltaTCon and PLR (for further informations:
  AixLib.DataBase.ThermalMachines.HeatPump.PerformanceData.LookUpTableNDNotManudacturer).
  The parameters QNom, THotNom, TSourceNom describe the nominal
  behaviour for a full load operation point e.g. W10W55 or B0W45. The
  nominal full load electircal power is calculated with the nominal COP
  and is constant for different TSource. The part load beaviour
  describes the part load of the compressor as a product of PLR and
  nominal full load electrical power (variable speed control). The
  thermal power and the thermal demand are calculated for any operation
  point as a function of COP and electrical power.
</p>
</html>"));
end ModularHeatPump_Water;
