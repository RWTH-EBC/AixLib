within AixLib.DataBase.HeatPump.PerformanceData.BaseClasses;
model DesignGenericHP

  parameter Modelica.Units.SI.Temperature THotNom=313.15 "Nominal temperature of THot"
   annotation (Dialog(tab="NotManufacturer", group="General machine information"));
  parameter Modelica.Units.SI.Temperature TSourceNom=278.15 "Nominal temperature of TSource"
   annotation (Dialog(tab="NotManufacturer", group="General machine information"));
  parameter Modelica.Units.SI.HeatFlowRate QNom=30000 "Nominal heat flow"
   annotation (Dialog(tab="NotManufacturer", group="General machine information"));
     parameter Modelica.Units.SI.TemperatureDifference DeltaTCon=7 "Temperature difference heat sink condenser"
   annotation (Dialog(tab="NotManufacturer", group="General machine information"));

     parameter Boolean FreDep=true "COP=f(compressor frequency)?";

     Modelica.Units.SI.HeatFlowRate QEvapNom;

  Modelica.Blocks.Math.Division NomPel "Nominal electric Power"
    annotation (Placement(transformation(extent={{116,66},{136,86}})));

  Modelica.Blocks.Math.Add add(k2=-1)
    annotation (Placement(transformation(extent={{178,68},{198,88}})));

  Modelica.Blocks.Sources.RealExpression tSourceNom(y=TSourceNom)
    annotation (Placement(transformation(extent={{-100,80},{-74,104}})));
  Modelica.Thermal.HeatTransfer.Celsius.FromKelvin fromKelvin3
    annotation (Placement(transformation(extent={{-10,-10},{10,10}},
        rotation=0,
        origin={-36,92})));
  Modelica.Thermal.HeatTransfer.Celsius.FromKelvin fromKelvin2
    annotation (Placement(transformation(extent={{-10,-10},{10,10}},
        rotation=0,
        origin={-56,34})));
  Modelica.Blocks.Sources.RealExpression qNom(y=QNom)
    annotation (Placement(transformation(extent={{68,72},{102,94}})));
  Modelica.Blocks.Sources.RealExpression deltaTCon(y=DeltaTCon)
    annotation (Placement(transformation(extent={{12,11},{-12,-11}},
        rotation=180,
        origin={-100,57})));
  Modelica.Blocks.Routing.Multiplex4 multiplex4_1 annotation (Placement(
        transformation(
        extent={{-10,-10},{10,10}},
        rotation=0,
        origin={0,70})));
  SDF.NDTable SDFCOPDesign(
    final nin=4,
    final readFromFile=true,
    final filename=filename_COP,
    final dataset="\COP",
    final dataUnit="-",
    final scaleUnits={"degC","Hz","K","degC"},
    final interpMethod=SDF.Types.InterpolationMethod.Linear,
    final extrapMethod=SDF.Types.ExtrapolationMethod.Hold)
    "SDF-Table data for COP" annotation (Placement(transformation(
        extent={{-12,-12},{12,12}},
        rotation=0,
        origin={38,104})));

  Modelica.Blocks.Sources.RealExpression NomFrequency(y=100)
    "Frequency if Modulating=true" annotation (Placement(transformation(
        extent={{11,12},{-11,-12}},
        rotation=180,
        origin={-189,92})));

  Modelica.Blocks.Sources.RealExpression tHotNom(y=THotNom) annotation (
      Placement(transformation(
        extent={{12,10},{-12,-10}},
        rotation=180,
        origin={-100,34})));

  Controls.Interfaces.VapourCompressionMachineControlBus        sigBus
    "Bus-connector used in a heat pump" annotation (Placement(
        transformation(
        extent={{-15,-14},{15,14}},
        rotation=0,
        origin={201,0})));
  Modelica.Blocks.Routing.Multiplex4 multiplex4_2 annotation (Placement(
        transformation(
        extent={{-10,-10},{10,10}},
        rotation=0,
        origin={-32,-28})));
  Modelica.Thermal.HeatTransfer.Celsius.FromKelvin fromKelvin1
    annotation (Placement(transformation(extent={{-10,-10},{10,10}},
        rotation=0,
        origin={-78,-38})));
  Modelica.Blocks.Interfaces.RealOutput PelFullLoadSetPoint(final unit="W",
      final displayUnit="kW") "maximal electric power at operating point"
    annotation (Placement(transformation(
        extent={{-10,-10},{10,10}},
        rotation=0,
        origin={224,-28})));
  Modelica.Blocks.Math.Division factor
    annotation (Placement(transformation(extent={{124,-44},{144,-24}})));
  Modelica.Blocks.Math.Product P_el_max
    annotation (Placement(transformation(extent={{168,-38},{188,-18}})));
  Modelica.Blocks.Math.Log log
    annotation (Placement(transformation(extent={{42,-38},{62,-18}})));
  Modelica.Blocks.Math.Log log1
    annotation (Placement(transformation(extent={{66,14},{86,34}})));
  SDF.NDTable SDF_PI_Design(
    final nin=4,
    final readFromFile=true,
    final filename=filename_PI,
    final dataset="\PI",
    final dataUnit="-",
    final scaleUnits={"degC","Hz","K","degC"},
    final interpMethod=SDF.Types.InterpolationMethod.Linear,
    final extrapMethod=SDF.Types.ExtrapolationMethod.Hold)
    "SDF-Table data for PressureRatio" annotation (Placement(transformation(
        extent={{-12,-12},{12,12}},
        rotation=0,
        origin={38,24})));

  SDF.NDTable SDF_PI_FullLoad(
    final nin=4,
    final readFromFile=true,
    final filename=filename_PI,
    final dataset="\PI",
    final dataUnit="-",
    final scaleUnits={"degC","Hz","K","degC"},
    final interpMethod=SDF.Types.InterpolationMethod.Linear,
    final extrapMethod=SDF.Types.ExtrapolationMethod.Hold)
    "SDF-Table data for PressureRatio" annotation (Placement(transformation(
        extent={{-12,-12},{12,12}},
        rotation=0,
        origin={10,-28})));

  Modelica.Blocks.Sources.BooleanExpression FrequencyDependency(y=FreDep)
    annotation (Placement(transformation(extent={{-200,62},{-166,86}})));
  Modelica.Blocks.Logical.Switch switch1
    annotation (Placement(transformation(extent={{-10,-10},{10,10}},
        rotation=0,
        origin={-138,74})));
  Modelica.Blocks.Sources.RealExpression NomFrequency1(y=50)
    "Frequency if Modulating=false" annotation (Placement(transformation(
        extent={{11,12},{-11,-12}},
        rotation=180,
        origin={-189,50})));
  SDF.NDTable SDFCOPNominal1(
    final nin=4,
    final readFromFile=true,
    final filename=filename_COP,
    final dataset="\COP",
    final dataUnit="-",
    final scaleUnits={"degC","Hz","K","degC"},
    final interpMethod=SDF.Types.InterpolationMethod.Linear,
    final extrapMethod=SDF.Types.ExtrapolationMethod.Hold)
    "SDF-Table data for COP" annotation (Placement(transformation(
        extent={{-12,-12},{12,12}},
        rotation=0,
        origin={4,-108})));

  Modelica.Blocks.Math.Product Q_th_max "max thermal power in operating point"
    annotation (Placement(transformation(extent={{80,-84},{100,-64}})));
  Modelica.Blocks.Math.Add add1(k1=-1)
    annotation (Placement(transformation(extent={{160,-78},{180,-58}})));
  SDF.NDTable SDF_T_FullLoad(
    final nin=4,
    final readFromFile=true,
    final filename=filename_T_Design,
    final dataset="\T_mean_comp",
    final dataUnit="K",
    final scaleUnits={"degC","Hz","K","degC"},
    final interpMethod=SDF.Types.InterpolationMethod.Linear,
    final extrapMethod=SDF.Types.ExtrapolationMethod.Hold)
    "SDF-Table data for mean compressor temperature" annotation (Placement(
        transformation(
        extent={{-12,-12},{12,12}},
        rotation=0,
        origin={4,-66})));

  SDF.NDTable SDF_T_Design(
    final nin=4,
    final readFromFile=true,
    final filename=filename_T_Design,
    final dataset="\T_mean_comp",
    final dataUnit="K",
    final scaleUnits={"degC","Hz","K","degC"},
    final interpMethod=SDF.Types.InterpolationMethod.Linear,
    final extrapMethod=SDF.Types.ExtrapolationMethod.Hold)
    "SDF-Table data for mean compressor temperature" annotation (Placement(
        transformation(
        extent={{-12,-12},{12,12}},
        rotation=0,
        origin={40,60})));

  Modelica.Blocks.Math.Product product3
    annotation (Placement(transformation(extent={{104,20},{124,40}})));
  Modelica.Blocks.Math.Product product4
    annotation (Placement(transformation(extent={{80,-44},{100,-24}})));
  parameter String filename=ModelicaServices.ExternalReferences.loadResource(
      "modelica://AixLib/DataBase/HeatPump/PerformanceData/TEMP_COMP_MEAN_Scroll_R410A.sdf")
    "File name" annotation (Dialog(tab="NotManufacturer"));
  parameter String filename_T_Design=
      ModelicaServices.ExternalReferences.loadResource(
      "modelica://AixLib/DataBase/HeatPump/PerformanceData/TEMP_COMP_MEAN_Scroll_R410A.sdf")
    "File name" annotation (Dialog(tab="NotManufacturer"));
  parameter String filename_COP=
      ModelicaServices.ExternalReferences.loadResource(
      "modelica://AixLib/DataBase/HeatPump/PerformanceData/COP_Scroll_R410A.sdf")
    "File name" annotation (Dialog(tab="NotManufacturer"));
  parameter String filename_PI=ModelicaServices.ExternalReferences.loadResource(
      "modelica://AixLib/DataBase/HeatPump/PerformanceData/PI_Scroll_R410A.sdf")
    "File name" annotation (Dialog(tab="NotManufacturer"));
  Modelica.Thermal.HeatTransfer.Celsius.ToKelvin toKelvin
    annotation (Placement(transformation(extent={{68,38},{88,58}})));
  Modelica.Thermal.HeatTransfer.Celsius.ToKelvin toKelvin1
    annotation (Placement(transformation(extent={{26,-76},{46,-56}})));
  Modelica.Blocks.Sources.RealExpression q_eva(y(
      quantity="Power",
      unit="W") = QEvapNom)
    annotation (Placement(transformation(extent={{242,16},{262,36}})));
  Modelica.Blocks.Routing.Multiplex4 multiplex4_3 annotation (Placement(
        transformation(
        extent={{-10,-10},{10,10}},
        rotation=0,
        origin={-46,-108})));
  Modelica.Thermal.HeatTransfer.Celsius.FromKelvin fromKelvin4
    annotation (Placement(transformation(extent={{-10,-10},{10,10}},
        rotation=0,
        origin={-152,-68})));
equation

  QEvapNom =
  noEvent(max(add.y, add1.y));


  connect(tSourceNom.y, fromKelvin3.Kelvin)
    annotation (Line(points={{-72.7,92},{-48,92}}, color={0,0,127}));
  connect(qNom.y, NomPel.u1) annotation (Line(points={{103.7,83},{103.7,82},{
          114,82}}, color={0,0,127}));
  connect(SDFCOPDesign.y, NomPel.u2)
    annotation (Line(points={{51.2,104},{62,104},{62,66},{110,66},{110,68},{114,
          68},{114,70}},                          color={0,0,127}));
  connect(multiplex4_1.y, SDFCOPDesign.u)
    annotation (Line(points={{11,70},{16,70},{16,104},{23.6,104}},
                                                 color={0,0,127}));
  connect(fromKelvin3.Celsius, multiplex4_1.u1[1]) annotation (Line(points={{-25,92},
          {-12,92},{-12,79}},                     color={0,0,127}));
  connect(deltaTCon.y, multiplex4_1.u3[1])
    annotation (Line(points={{-86.8,57},{-22,57},{-22,67},{-12,67}},
                                                            color={0,0,127}));
  connect(fromKelvin2.Celsius, multiplex4_1.u4[1])
    annotation (Line(points={{-45,34},{-12,34},{-12,61}}, color={0,0,127}));
  connect(fromKelvin2.Kelvin, tHotNom.y) annotation (Line(points={{-68,34},{
          -86.8,34}},                       color={0,0,127}));
  connect(deltaTCon.y, multiplex4_2.u3[1]) annotation (Line(points={{-86.8,57},
          {-44,57},{-44,-12},{-52,-12},{-52,-31},{-44,-31}},
                                       color={0,0,127}));
  connect(fromKelvin3.Celsius, multiplex4_2.u1[1]) annotation (Line(points={{-25,92},
          {-20,92},{-20,0},{-54,0},{-54,-19},{-44,-19}},
                                               color={0,0,127}));
  connect(NomPel.y,P_el_max. u1) annotation (Line(points={{137,76},{148,76},{
          148,72},{164,72},{164,-12},{158,-12},{158,-22},{166,-22}}, color={0,0,
          127}));
  connect(SDF_PI_FullLoad.y, log.u) annotation (Line(points={{23.2,-28},{40,-28}},
                              color={0,0,127}));
  connect(SDF_PI_Design.y, log1.u)
    annotation (Line(points={{51.2,24},{64,24}}, color={0,0,127}));
  connect(multiplex4_1.y, SDF_PI_Design.u) annotation (Line(points={{11,70},{14,
          70},{14,24},{23.6,24}}, color={0,0,127}));
  connect(multiplex4_2.y,SDF_PI_FullLoad. u) annotation (Line(points={{-21,-28},
          {-4.4,-28}},
        color={0,0,127}));
  connect(factor.y, P_el_max.u2)
    annotation (Line(points={{145,-34},{166,-34}}, color={0,0,127}));
  connect(P_el_max.y, PelFullLoadSetPoint)
    annotation (Line(points={{189,-28},{224,-28}},
                                                 color={0,0,127}));
  connect(NomFrequency.y, switch1.u1) annotation (Line(points={{-176.9,92},{
          -158,92},{-158,82},{-150,82}},
                                    color={0,0,127}));
  connect(FrequencyDependency.y, switch1.u2)
    annotation (Line(points={{-164.3,74},{-150,74}}, color={255,0,255}));
  connect(NomFrequency1.y, switch1.u3) annotation (Line(points={{-176.9,50},{
          -158,50},{-158,66},{-150,66}},
                                    color={0,0,127}));
  connect(switch1.y, multiplex4_1.u2[1])
    annotation (Line(points={{-127,74},{-69.5,74},{-69.5,73},{-12,73}},
                                                           color={0,0,127}));
  connect(switch1.y, multiplex4_2.u2[1]) annotation (Line(points={{-127,74},{
          -70,74},{-70,-25},{-44,-25}},
                                     color={0,0,127}));
  connect(qNom.y, add.u1) annotation (Line(points={{103.7,83},{106,83},{106,94},
          {168,94},{168,84},{176,84}}, color={0,0,127}));
  connect(NomPel.y, add.u2) annotation (Line(points={{137,76},{148,76},{148,72},
          {176,72}}, color={0,0,127}));
  connect(SDFCOPNominal1.y,Q_th_max. u2)
    annotation (Line(points={{17.2,-108},{68,-108},{68,-80},{78,-80}},
                                                            color={0,0,127}));
  connect(P_el_max.y,Q_th_max. u1) annotation (Line(points={{189,-28},{196,-28},
          {196,-48},{68,-48},{68,-68},{78,-68}}, color={0,0,127}));
  connect(Q_th_max.y, add1.u2)
    annotation (Line(points={{101,-74},{158,-74}}, color={0,0,127}));
  connect(P_el_max.y, add1.u1) annotation (Line(points={{189,-28},{194,-28},{
          194,-48},{130,-48},{130,-62},{158,-62}}, color={0,0,127}));
  connect(fromKelvin1.Celsius, multiplex4_2.u4[1]) annotation (Line(points={{
          -67,-38},{-52,-38},{-52,-46},{-44,-46},{-44,-37}}, color={0,0,127}));
  connect(multiplex4_1.y, SDF_T_Design.u) annotation (Line(points={{11,70},{14,
          70},{14,60},{25.6,60}},            color={0,0,127}));
  connect(product3.y, factor.u2) annotation (Line(points={{125,30},{130,30},{
          130,10},{112,10},{112,-40},{122,-40}}, color={0,0,127}));
  connect(log.y, product4.u1)
    annotation (Line(points={{63,-28},{78,-28}}, color={0,0,127}));
  connect(product4.y, factor.u1) annotation (Line(points={{101,-34},{104,-34},{
          104,-32},{106,-32},{106,-28},{122,-28}}, color={0,0,127}));
  connect(multiplex4_2.y, SDF_T_FullLoad.u) annotation (Line(points={{-21,-28},
          {-16,-28},{-16,-58},{-22,-58},{-22,-66},{-10.4,-66}},
                                             color={0,0,127}));
  connect(log1.y, product3.u2)
    annotation (Line(points={{87,24},{102,24}}, color={0,0,127}));
  connect(sigBus.TConOutMea, fromKelvin1.Kelvin) annotation (Line(
      points={{201.075,0.07},{-118,0.07},{-118,-38},{-90,-38}},
      color={255,204,51},
      thickness=0.5), Text(
      string="%first",
      index=-1,
      extent={{-6,3},{-6,3}},
      horizontalAlignment=TextAlignment.Right));
  connect(SDF_T_Design.y, toKelvin.Celsius) annotation (Line(points={{53.2,60},
          {58,60},{58,48},{66,48}},    color={0,0,127}));
  connect(toKelvin.Kelvin, product3.u1) annotation (Line(points={{89,48},{94,48},
          {94,36},{102,36}},                                   color={0,0,127}));
  connect(SDF_T_FullLoad.y, toKelvin1.Celsius) annotation (Line(points={{17.2,
          -66},{24,-66}},                       color={0,0,127}));
  connect(toKelvin1.Kelvin, product4.u2) annotation (Line(points={{47,-66},{54,
          -66},{54,-44},{68,-44},{68,-40},{78,-40}},color={0,0,127}));
  connect(q_eva.y, sigBus.QEvapNom) annotation (Line(points={{263,26},{280,26},{
          280,24},{296,24},{296,6},{201.075,6},{201.075,0.07}}, color={0,0,127}),
      Text(
      string="%second",
      index=1,
      extent={{6,3},{6,3}},
      horizontalAlignment=TextAlignment.Left));
  connect(fromKelvin1.Celsius, multiplex4_3.u4[1]) annotation (Line(points={{
          -67,-38},{-52,-38},{-52,-92},{-66,-92},{-66,-117},{-58,-117}}, color=
          {0,0,127}));
  connect(switch1.y, multiplex4_3.u2[1]) annotation (Line(points={{-127,74},{
          -122,74},{-122,-105},{-58,-105}}, color={0,0,127}));
  connect(deltaTCon.y, multiplex4_3.u3[1]) annotation (Line(points={{-86.8,57},
          {-44,57},{-44,-12},{-52,-12},{-52,-36},{-58,-36},{-58,-66},{-60,-66},
          {-60,-90},{-68,-90},{-68,-111},{-58,-111}}, color={0,0,127}));
  connect(fromKelvin4.Celsius, multiplex4_3.u1[1]) annotation (Line(points={{
          -141,-68},{-58,-68},{-58,-99}}, color={0,0,127}));
  connect(sigBus.TEvaInMea, fromKelvin4.Kelvin) annotation (Line(
      points={{201.075,0.07},{-180,0.07},{-180,-68},{-164,-68}},
      color={255,204,51},
      thickness=0.5), Text(
      string="%first",
      index=-1,
      extent={{-6,3},{-6,3}},
      horizontalAlignment=TextAlignment.Right));
  connect(multiplex4_3.y, SDFCOPNominal1.u)
    annotation (Line(points={{-35,-108},{-10.4,-108}}, color={0,0,127}));
  annotation (
    Icon(coordinateSystem(preserveAspectRatio=false, extent={{-200,-160},{200,
            160}})),
    Diagram(coordinateSystem(preserveAspectRatio=false, extent={{-200,-160},{
            200,160}}), graphics={Rectangle(
          extent={{-200,160},{202,0}},
          lineColor={28,108,200},
          fillColor={215,215,215},
          fillPattern=FillPattern.Solid), Rectangle(
          extent={{-200,0},{200,-160}},
          lineColor={28,108,200},
          fillColor={244,125,35},
          fillPattern=FillPattern.Solid),
        Text(
          extent={{-76,-130},{88,-140}},
          textColor={28,108,200},
          textString="Off-Design Full-Load & Evap-Power"),
        Text(
          extent={{-62,142},{102,132}},
          textColor={28,108,200},
          textString="Design Full-Load & Evap-Power")}),
    Documentation(info="<html><p>
  Auslegung des Betriebspunktes indem die maximale elektrische Leistung
  vorliegt
</p>
</html>"));
end DesignGenericHP;
