within AixLib.Airflow.AirHandlingUnit.ModularAirHandlingUnit;
model NoModularAHU "No Modular AHU (dummy model)"
  extends AixLib.Airflow.AirHandlingUnit.ModularAirHandlingUnit.BaseClasses.PartialModularAHU;
  // dummys
  Modelica.Blocks.Sources.Constant dummyT_supplyAirOut(k=293)
    annotation (Placement(transformation(extent={{100,-38},{118,-20}})));
  Modelica.Blocks.Sources.Constant dummyPhi_supply(k=0.5)
    annotation (Placement(transformation(extent={{104,-70},{122,-52}})));
  Modelica.Blocks.Sources.Constant dumZerPow(k=0)
    annotation (Placement(transformation(extent={{-12,-94},{-30,-76}})));

equation
  connect(dummyPhi_supply.y, phiSup) annotation (Line(points={{122.9,-61},{141.45,
          -61},{141.45,-60},{160,-60}}, color={0,0,127}));
  connect(dummyT_supplyAirOut.y, TSup) annotation (Line(points={{118.9,-29},{146,
          -29},{146,-27},{159,-27}}, color={0,0,127}));
  connect(dumZerPow.y, Pel) annotation (Line(points={{-30.9,-85},{-60,-85},
          {-60,-100}}, color={0,0,127}));
  connect(dumZerPow.y, QHum_flow) annotation (Line(points={{-30.9,-85},{-60,
          -85},{-60,-86},{-90,-86},{-90,-100}}, color={0,0,127}));
  connect(dumZerPow.y, QHea_flow) annotation (Line(points={{-30.9,-85},{-60,
          -85},{-60,-86},{-120,-86},{-120,-100}}, color={0,0,127}));
  connect(dumZerPow.y, QCoo_flow) annotation (Line(points={{-30.9,-85},{-60,
          -85},{-60,-86},{-150,-86},{-150,-100}}, color={0,0,127}));
  annotation (Icon(coordinateSystem(preserveAspectRatio=false, extent={{-160,-100},
            {160,100}})),                                        Diagram(
        coordinateSystem(preserveAspectRatio=false, extent={{-160,-100},{160,100}})),
    Documentation(info="<html>
<p>Dummy model that is used if no modular air handling unit is used in <a href=\"AixLib.ThermalZones.ReducedOrder.Multizone.MultizoneEquipped\">AixLib.ThermalZones.ReducedOrder.Multizone.MultizoneEquipped</a>.</p>
<p>The model has no physical behaviour. All outputs are set to constant values:
a supply air temperature of 293 K, a relative humidity of the supply air of 0.5
and zero electrical power and zero heat flow rates.</p>
</html>", revisions="<html>
<ul>
<li>January, 2026 by Jonatan Höpp:<br/>
    First Implementation.
  </li>
</ul>
</html>"));
end NoModularAHU;
