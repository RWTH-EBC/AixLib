within AixLib.Controls.Continuous;
model PITemp "PI controller that can switch the output range of the controller"

  Modelica.Blocks.Interfaces.RealInput setPoint annotation (Placement(
        transformation(
        origin={-80,90},
        extent={{-10,-10},{10,10}},
        rotation=270)));
  Modelica.Thermal.HeatTransfer.Interfaces.HeatPort_a heatPort annotation (
      Placement(transformation(extent={{-70,-100},{-50,-80}}),
        iconTransformation(extent={{-70,-100},{-50,-80}})));
  parameter Real h = 1 "upper limit controller output" annotation(Dialog(group = "Control"));
  parameter Real l = 0 "lower limit of controller output" annotation(Dialog(group = "Control"));
  parameter Real KR = 1 "Gain" annotation(Dialog(group = "Control"));
  parameter Modelica.Units.SI.Time TN=1 "Time Constant (T>0 required)"
    annotation (Dialog(group="Control"));

  parameter Modelica.Units.SI.Time timRamOn = 0 "Rising time of the trapezoid that scales the output after switching off";
  parameter Modelica.Units.SI.Time timRamOff = 60 "Time the output needs to ramp down to zero after switching off";

  Modelica.Blocks.Interfaces.RealOutput y annotation(Placement(transformation(extent = {{80, -10}, {100, 10}}), iconTransformation(extent = {{80, -10}, {100, 10}})));
  parameter Boolean rangeSwitch = false "Switch controller output range";
  Modelica.Blocks.Interfaces.BooleanInput onOff "Switches Controler on and off" annotation(Placement(transformation(extent = {{-120, -80}, {-80, -40}}), iconTransformation(extent = {{-100, -60}, {-80, -40}})));
  Modelica.Blocks.Logical.Switch switch2 annotation(Placement(transformation(extent = {{56, -18}, {76, 2}})));
  Modelica.Blocks.Logical.TriggeredTrapezoid triggeredTrapezoid(rising=
        timRamOn, falling=timRamOff)                                                 annotation(Placement(transformation(extent = {{-40, -60}, {-20, -40}})));
  Modelica.Blocks.Math.Product product annotation(Placement(transformation(extent = {{26, -34}, {46, -54}})));
  AixLib.Controls.Continuous.LimPID PI(k = KR, yMax = if rangeSwitch then -l else h, yMin = if rangeSwitch then -h else l, controllerType = Modelica.Blocks.Types.SimpleController.PI, Ti = TN, Td = 0.1,
    reset=AixLib.Types.Reset.Parameter,
    y_reset=0)                                                                                                                                                                                            annotation(Placement(transformation(extent = {{-18, 30}, {2, 50}})));
  Modelica.Thermal.HeatTransfer.Sensors.TemperatureSensor temperatureSensor annotation(Placement(transformation(origin = {-60, -70}, extent = {{-10, -10}, {10, 10}}, rotation = 90)));
equation
  connect(switch2.y, y) annotation(Line(points = {{77, -8}, {79.5, -8}, {79.5, 0}, {90, 0}}, color = {0, 0, 127}));
  connect(onOff, switch2.u2) annotation(Line(points={{-100,-60},{-76,-60},{-76,
          -8},{54,-8}},                                                                                                                             color = {255, 0, 255}));
  connect(onOff, triggeredTrapezoid.u) annotation(Line(points={{-100,-60},{-76,
          -60},{-76,-50},{-42,-50}},                                                                                                       color = {255, 0, 255}));
  connect(triggeredTrapezoid.y, product.u1) annotation(Line(points = {{-19, -50}, {24, -50}}, color = {0, 0, 127}));
  connect(product.y, switch2.u3) annotation(Line(points = {{47, -44}, {50, -44}, {50, -16}, {54, -16}}, color = {0, 0, 127}));
  connect(PI.y, switch2.u1) annotation(Line(points = {{3, 40}, {24, 40}, {24, 0}, {54, 0}}, color = {0, 0, 127}));
  connect(PI.y, product.u2) annotation(Line(points = {{3, 40}, {14, 40}, {14, -38}, {24, -38}}, color = {0, 0, 127}));
  connect(setPoint, PI.u_s)
    annotation (Line(points={{-80,90},{-80,40},{-20,40}}, color={0,0,127}));
  connect(temperatureSensor.port, heatPort)
    annotation (Line(points={{-60,-80},{-60,-90}}, color={191,0,0}));
  connect(onOff, PI.trigger) annotation (Line(points={{-100,-60},{-76,-60},{-76,
          -8},{-16,-8},{-16,28}}, color={255,0,255}));
  connect(temperatureSensor.T, PI.u_m) annotation (Line(points={{-60,-59},{-60,-6},
          {-8,-6},{-8,28}}, color={0,0,127}));
  annotation (Documentation(info="<html><h4>
  <span style=\"color:#008000\">Overview</span>
</h4>
<p>
  Based on a model by Alexander Hoh with some modifications and the
  Modelica Standard Library PI controller. If switched on, it controls the
  temperature of the thermal port to the set point and the output is the
  output of the PI controller. If switched off, the output of the PI controller
  is multiplied with the output of a
  <a href=\"modelica://Modelica.Blocks.Logical.TriggeredTrapezoid\">TriggeredTrapezoid</a>,
  so that the output ramps down to zero within the time <code>timRamOff</code>.
  The rising time of the trapezoid <code>timRamOn</code> only has an effect if the
  controller is switched off before the rising of the trapezoid is completed.
</p>
</html>", revisions="<html>
<ul>
  <li>
    <i>July, 2026&#160;</i> by Hendrik van der Stok:<br/>
    Fixed wrong output when switching on
    (<a href=\"https://github.com/RWTH-EBC/AixLib/issues/1641\">#1641</a>) and
    added the ramp times of the TriggeredTrapezoid as parameters.
  </li>
  <li>
    <i>April, 2016&#160;</i> by Peter Remmen:<br/>
    Moved from Utilities to Controls
  </li>
  <li>
    <i>October 7, 2013&#160;</i> by Ole Odendahl:<br/>
    Formatted documentation appropriately
  </li>
  <li>by Peter Matthes:<br/>
    Implemented.
  </li>
</ul>
</html>"), Icon(graphics={  Rectangle(extent = {{-80, 80}, {80, -80}}, lineColor = {135, 135, 135}, fillColor = {255, 255, 170},
            fillPattern =                                                                                                   FillPattern.Solid), Text(extent = {{-58, 32}, {62, -20}}, lineColor = {175, 175, 175}, textString = "%name")}));
end PITemp;
