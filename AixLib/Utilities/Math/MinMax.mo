within AixLib.Utilities.Math;
block MinMax
  "MinMax element for vector input"
  extends Modelica.Blocks.Icons.Block;

  parameter Integer nu(min=1)=1 "Number of input connections";

  Modelica.Blocks.Interfaces.RealInput u[nu] "Input vector"
    annotation (Placement(transformation(extent={{-140,20},{-100,-20}}),
        iconTransformation(extent={{-140,20},{-100,-20}})));
  Modelica.Blocks.Interfaces.RealOutput yMax "Maximum value of input vector"
    annotation (Placement(transformation(extent={{100,50},{120,70}})));
  Modelica.Blocks.Interfaces.RealOutput yMin "Minimum value of input vector"
    annotation (Placement(transformation(extent={{100,-70},{120,-50}})));
  Modelica.Blocks.Interfaces.IntegerOutput indMax "Vector index of maximum value"
    annotation (Placement(transformation(extent={{100,84},{120,104}})));
  Modelica.Blocks.Interfaces.IntegerOutput indMin "Vector index of minimum value"
    annotation (Placement(transformation(extent={{100,-104},{120,-84}})));


algorithm

  yMax := u[1];
  indMax := 1;
  yMin := u[1];
  indMin := 1;
  for i in 2:nu loop
    if u[i] > yMax then
      yMax := u[i];
      indMax := i;
    end if;
    if u[i] < yMin then
      yMin := u[i];
      indMin := i;
    end if;
  end for;


annotation (defaultComponentName="minMax",
Documentation(info="<html>
<p>
Outputs the minimum and maximum of a vector input including the
respective vector indices of the minimum and maximum value.
</p>
</html>",
revisions="<html>
<ul>

  <li>January, 2026 by Jonatan Höpp:<br/>
    First implementation
  </li>
</ul>
</html>"), Icon(graphics={Text(
          extent={{-74,90},{70,-70}},
          textColor={0,0,255},
          textString="max
          min")}));
end MinMax;
