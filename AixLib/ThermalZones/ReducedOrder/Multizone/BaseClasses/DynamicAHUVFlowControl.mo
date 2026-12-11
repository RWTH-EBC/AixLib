within AixLib.ThermalZones.ReducedOrder.Multizone.BaseClasses;
model DynamicAHUVFlowControl "Dynamic control of air volume flow in AHU to control zone temperature"
  extends Modelica.Blocks.Icons.Block;

  parameter Integer numZones = 1 "Number of zones";
  parameter AixLib.DataBase.ThermalZones.ZoneBaseRecord zoneParam[numZones]
    "Records of zones";

  parameter Boolean dynVFloCtrAHU=false
    "Status of dynamic AHU control depending on room temperature";

  parameter Modelica.Units.SI.Time timIntHea(min=1) = 300
  "Time constant of heating PI controller" annotation (Dialog(enable=dynVFloCtrAHU));
  parameter Modelica.Units.SI.Time timIntCoo(min=1) = 300
  "Time constant of cooling PI controller" annotation (Dialog(enable=dynVFloCtrAHU));

  parameter Real gainVFloHeaMax(min=Modelica.Constants.eps) = 2
    "Maximum volume flow gain for further heating power" annotation (Dialog(enable=dynVFloCtrAHU));
  parameter Real gainVFloCooMax(min=Modelica.Constants.eps) = 2
    "Maximum volume flow gain for further cooling power" annotation (Dialog(enable=dynVFloCtrAHU));

  parameter Modelica.Units.SI.Temperature TThrHeaAHU(min=273.15)=290.15
    "Temperature after HRS in AHU above which there is no AHU heating for temperature reasons (humidification/dehumidification still possible)"
    annotation (Dialog(enable=dynVFloCtrAHU));
  parameter Modelica.Units.SI.Temperature TThrCooAHU(min=273.15)=294.15
    "Temperature after HRS in AHU below which there is no AHU cooling for temperature reasons (humidification/dehumidification still possible)"
    annotation (Dialog(enable=dynVFloCtrAHU));

  Modelica.Blocks.Interfaces.RealOutput VSetAHU_flow[numZones]
    "Adjusted relative set volume flow of AHU per zone"
    annotation (
      Placement(transformation(extent={{-100,-20},{-140,20}}),
        iconTransformation(extent={{-100,-20},{-140,20}})));
  Modelica.Blocks.Interfaces.RealInput VAHUIn_flow
    "Original relative set volume flow of AHU"
    annotation (Placement(
        transformation(
        extent={{20,20},{-20,-20}},
        rotation=0,
        origin={120,60}),  iconTransformation(
        extent={{-20,-20},{20,20}},
        rotation=180,
        origin={120,60})));

  AixLib.Controls.Continuous.LimPID PICoo[numZones](
    each k=max(0.25*gainVFloCooMax, Modelica.Constants.eps),
    each yMax=max(gainVFloCooMax, 1),
    each yMin=1,
    each controllerType=Modelica.Blocks.Types.SimpleController.PI,
    each Ti=max(timIntCoo, 1),
    each Td=0.1,
    each reverseActing=false,
    each reset=AixLib.Types.Reset.Parameter,
    each y_reset=1)   annotation (Placement(transformation(extent={{0,-40},{-20,-60}})));
  AixLib.Controls.Continuous.LimPID PIHea[numZones](
    each k=max(0.25*gainVFloHeaMax, Modelica.Constants.eps),
    each yMax=max(gainVFloHeaMax, 1),
    each yMin=1,
    each controllerType=Modelica.Blocks.Types.SimpleController.PI,
    each Ti=max(timIntHea, 1),
    each Td=0.1,
    each reverseActing=true,
    each reset=AixLib.Types.Reset.Parameter,
    each y_reset=1)   annotation (Placement(transformation(extent={{0,40},{-20,60}})));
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
  Modelica.Blocks.Logical.Switch swiOff[numZones]
    annotation (Placement(transformation(extent={{-12,-8},{-28,8}})));
  Modelica.Blocks.Sources.Constant const6[numZones](each k=1)
    annotation (Placement(transformation(extent={{-48,-30},{-40,-22}})));
  Modelica.Blocks.Sources.BooleanExpression booExpOnOff[numZones](y={(
        notHysHea[i].y and not hysCoo[i].y) or (hysCoo[i].y and not notHysHea[
        i].y) for i in 1:numZones})
    "True if volume flow control of zone is active"
    annotation (Placement(transformation(extent={{80,-20},{70,-8}})));
  Modelica.Blocks.Math.Product pro[numZones]
    annotation (Placement(transformation(extent={{-84,6},{-96,-6}})));
  Modelica.Blocks.Routing.Replicator rep(nout=numZones)
    annotation (Placement(transformation(extent={{-30,80},{-50,100}})));
  Modelica.Blocks.Logical.Switch swiHeaCoo[numZones]
    annotation (Placement(transformation(extent={{22,-8},{6,8}})));
  Modelica.Blocks.Logical.Switch swiOnOff[numZones]
    annotation (Placement(transformation(extent={{-58,-8},{-74,8}})));
  Modelica.Blocks.Sources.BooleanConstant booCon[numZones](
    each k=dynVFloCtrAHU)
    annotation (Placement(transformation(extent={{-70,-34},{-58,-22}})));
  AixLib.Utilities.Logical.DynamicHysteresis hysHea[numZones]
    annotation (Placement(transformation(extent={{80,60},{60,40}})));
  Modelica.Blocks.Sources.Constant const5[numZones](each k=TThrHeaAHU)
    annotation (Placement(transformation(extent={{34,74},{46,86}})));
  AixLib.Utilities.Logical.DynamicHysteresis hysCoo[numZones]
    annotation (Placement(transformation(extent={{80,-60},{60,-40}})));
  Modelica.Blocks.Sources.Constant const7[numZones](each k=TThrCooAHU)
    annotation (Placement(transformation(extent={{46,-92},{58,-80}})));
  Modelica.Blocks.Math.Add add2[numZones](each k1=+1, each k2=-1) annotation (Placement(
        transformation(
        extent={{5,5},{-5,-5}},
        rotation=-90,
        origin={75,-71})));
  Modelica.Blocks.Sources.RealExpression reaExp[numZones](
    each y=(TThrCooAHU - TThrHeaAHU)/4)
    annotation (Placement(transformation(extent={{160,-10},{140,10}})));
  Modelica.Blocks.Math.Add add3[numZones](each k1=+1, each k2=+1) annotation (Placement(
        transformation(
        extent={{-5,-5},{5,5}},
        rotation=-90,
        origin={67,71})));
  Modelica.Blocks.Sources.BooleanExpression booExpHeaCoo[numZones](y={
        notHysHea[i].y and not hysCoo[i].y for i in 1:numZones})
    "True if zone is in heating mode, false if in cooling mode"
    annotation (Placement(transformation(extent={{40,-6},{30,6}})));
  Modelica.Blocks.MathBoolean.Not notHysHea[numZones]
    annotation (Placement(transformation(extent={{52,52},{44,60}})));
  Modelica.Blocks.Interfaces.RealInput TMea[numZones](
    each final quantity="ThermodynamicTemperature",
    each final unit="K",
    each displayUnit="degC",
    each min=0) "Measured air temperatures of zones"
                annotation (Placement(transformation(
        extent={{20,20},{-20,-20}},
        rotation=0,
        origin={118,-60}),
                         iconTransformation(
        extent={{-20,-20},{20,20}},
        rotation=180,
        origin={118,-60})));

  Modelica.Blocks.Logical.Or orResHea[numZones]
    annotation (Placement(transformation(extent={{20,30},{10,40}})));
  Modelica.Blocks.Logical.Or orResCoo[numZones]
    annotation (Placement(transformation(extent={{20,-30},{10,-40}})));
  Modelica.Blocks.MathBoolean.RisingEdge risEdg1[numZones]
    annotation (Placement(transformation(extent={{34,38},{26,46}})));
  Modelica.Blocks.MathBoolean.RisingEdge risEdg2[numZones]
    annotation (Placement(transformation(extent={{64,2},{56,10}})));
  Modelica.Blocks.MathBoolean.RisingEdge risEdg3[numZones]
    annotation (Placement(transformation(extent={{44,-54},{36,-46}})));
equation
  connect(const6.y, swiOff.u3)
    annotation (Line(points={{-39.6,-26},{-34,-26},{-34,-14},{-14,-14},{-14,-8},
          {-12,-8},{-12,-6.4},{-10.4,-6.4}},       color={0,0,127}));
  connect(rep.y, pro.u2) annotation (Line(points={{-51,90},{-80,90},{
          -80,3.6},{-82.8,3.6}},
                              color={0,0,127}));
  connect(VAHUIn_flow, rep.u) annotation (Line(points={{120,60},{90,60},
          {90,90},{-28,90}},  color={0,0,127}));
  connect(const6.y, swiOnOff.u3) annotation (Line(points={{-39.6,-26},{-34,-26},
          {-34,-14},{-48,-14},{-48,-6},{-52,-6},{-52,-6.4},{-56.4,-6.4}},
                                           color={0,0,127}));
  connect(booCon.y, swiOnOff.u2) annotation (Line(points={{-57.4,-28},
          {-52,-28},{-52,0},{-56.4,0}},
        color={255,0,255}));
  connect(swiOnOff.y, pro.u1) annotation (Line(points={{-74.8,0},{-80,0},
          {-80,-3.6},{-82.8,-3.6}},
                         color={0,0,127}));
  connect(pro.y, VSetAHU_flow)
    annotation (Line(points={{-96.6,0},{-120,0}},
                                                color={0,0,127}));
  connect(const7.y, add2.u1) annotation (Line(points={{58.6,-86},{72,-86},{72,-77}},
                 color={0,0,127}));
  connect(reaExp.y, add2.u2) annotation (Line(points={{139,0},{130,0},{130,
          -86},{78,-86},{78,-77}},   color={0,0,127}));
  connect(const5.y, add3.u2)
    annotation (Line(points={{46.6,80},{64,80},{64,77}},    color={0,0,127}));
  connect(reaExp.y, add3.u1) annotation (Line(points={{139,0},{130,0},{130,
          86},{70,86},{70,77}},   color={0,0,127}));
  connect(TSetCool, PICoo.u_s) annotation (Line(points={{-30,-120},{-30,-80},
          {12,-80},{12,-50},{2,-50}},  color={0,0,127}));
  connect(TSetHeat, PIHea.u_s) annotation (Line(points={{30,-120},{30,-38},
          {50,-38},{50,50},{2,50}},    color={0,0,127}));
  connect(booExpHeaCoo.y, swiHeaCoo.u2)
    annotation (Line(points={{29.5,0},{23.6,0}}, color={255,0,255}));
  connect(swiHeaCoo.y, swiOff.u1) annotation (Line(points={{5.2,0},
          {-2,0},{-2,6},{-10,6},{-10,6.4},{-10.4,6.4}}, color={0,0,127}));
  connect(hysHea.y, notHysHea.u)
    annotation (Line(points={{59,50},{56,50},{56,56},{53.6,56}},
                                                           color={255,0,255}));
  connect(const7.y, hysCoo.uHigh) annotation (Line(points={{58.6,-86},
          {66,-86},{66,-62},{67,-62}}, color={0,0,127}));
  connect(add3.y, hysHea.uHigh)
    annotation (Line(points={{67,65.5},{67,62}}, color={0,0,127}));
  connect(const5.y, hysHea.uLow) annotation (Line(points={{46.6,80},{
          64,80},{64,82},{75,82},{75,62}}, color={0,0,127}));
  connect(add2.y, hysCoo.uLow)
    annotation (Line(points={{75,-65.5},{75,-62}}, color={0,0,127}));
  connect(TMea, hysHea.u)
    annotation (Line(points={{118,-60},{90,-60},{90,50},{82,50}},
                                                        color={0,0,127}));
  connect(TMea, hysCoo.u)
    annotation (Line(points={{118,-60},{90,-60},{90,-50},{82,-50}},
                                                          color={0,0,127}));
  connect(TMea, PIHea.u_m) annotation (Line(points={{118,-60},{90,-60},
          {90,-36},{28,-36},{28,-10},{44,-10},{44,28},{-10,28},{-10,38}},
                              color={0,0,127}));
  connect(TMea, PICoo.u_m) annotation (Line(points={{118,-60},{90,-60},
          {90,-30},{-10,-30},{-10,-38}},
                                color={0,0,127}));
  connect(swiOff.y, swiOnOff.u1) annotation (Line(points={{-28.8,0},{-40,0},
          {-40,6.4},{-56.4,6.4}}, color={0,0,127}));
  connect(orResHea.y, PIHea.trigger)
    annotation (Line(points={{9.5,35},{-2,35},{-2,38}}, color={255,0,255}));
  connect(orResCoo.y, PICoo.trigger) annotation (Line(points={{9.5,-35},
          {9.5,-34},{-2,-34},{-2,-38}}, color={255,0,255}));
  connect(PIHea.y, swiHeaCoo.u1) annotation (Line(points={{-21,
          50},{-40,50},{-40,20},{23.6,20},{23.6,6.4}}, color={0,0,127}));
  connect(PICoo.y, swiHeaCoo.u3) annotation (Line(points={{-21,
          -50},{-28,-50},{-28,-20},{23.6,-20},{23.6,-6.4}}, color={0,0,127}));
  connect(notHysHea.y, risEdg1.u) annotation (Line(points={{43.2,56},
          {40,56},{40,42},{35.6,42}}, color={255,0,255}));
  connect(risEdg1.y, orResHea.u1)
    annotation (Line(points={{25.2,42},{21,42},{21,35}}, color={255,0,255}));
  connect(risEdg2.y, orResCoo.u2) annotation (Line(points={{55.2,6},{46,6},{
          46,-31},{21,-31}}, color={255,0,255}));
  connect(hysCoo.y, risEdg3.u)
    annotation (Line(points={{59,-50},{45.6,-50}}, color={255,0,255}));
  connect(risEdg3.y, orResCoo.u1) annotation (Line(points={{35.2,-50},{26,
          -50},{26,-35},{21,-35}}, color={255,0,255}));
  connect(risEdg2.y, orResHea.u2) annotation (Line(points={{55.2,6},{46,6},{
          46,31},{21,31}}, color={255,0,255}));
  connect(booExpOnOff.y, risEdg2.u) annotation (Line(points={{69.5,
          -14},{66,-14},{66,-4},{74,-4},{74,6},{65.6,6}}, color={255,0,255}));
  connect(booExpOnOff.y, swiOff.u2) annotation (Line(points={{
          69.5,-14},{-4,-14},{-4,0},{-10.4,0}}, color={255,0,255}));
  annotation (Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
    <p>Model that may dynamically control the volume flow per thermal zone through
    air handling unit to support heating or cooling in thermal zones in the
    <a href=\"AixLib.ThermalZones.ReducedOrder.Multizone.MultizoneEquipped\">AixLib.ThermalZones.ReducedOrder.Multizone.MultizoneEquipped</a>.</p>
<p>Control parameters need to be adjusted accordingly.</p>
</html>", revisions="<html>
<ul>
<li>January, 2026 by Jonatan Höpp:<br/>
    First Implementation.
  </li>
</ul>
</html>"));
end DynamicAHUVFlowControl;
