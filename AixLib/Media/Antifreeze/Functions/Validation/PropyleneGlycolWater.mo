within AixLib.Media.Antifreeze.Functions.Validation;
model PropyleneGlycolWater "Validation model for antifreeze mixture"
  extends Modelica.Icons.Example;
  constant Real conPhi(unit="1/s") = 1.0 "Conversion factor";
  constant Real conX_a(unit="1/s") =
    (AixLib.Media.Antifreeze.Functions.PropyleneGlycolWater.X_a_max-
     AixLib.Media.Antifreeze.Functions.PropyleneGlycolWater.X_a_min)
      "Conversion factor";

  parameter Modelica.Units.SI.Temperature T = 293.15 "Temperature";
  Real phi
    "Volume fraction of antifreeze";
  Modelica.Units.SI.MassFraction X_a_phi
    "Mass fraction of antifreeze";
  Modelica.Units.SI.MassFraction X_a
    "Mass fraction of antifreeze";

  Modelica.Units.SI.Density d(displayUnit="kg/m3")
    "Density of antifreeze-water mixture";
  Modelica.Units.SI.DynamicViscosity eta
      "Dynamic Viscosity of antifreeze-water mixture";
  Modelica.Units.SI.Temperature Tf
    "Temperature of fusion of antifreeze-water mixture";
  Modelica.Units.SI.SpecificHeatCapacity cp
    "Specific heat capacity of antifreeze-water mixture";
  Modelica.Units.SI.ThermalConductivity lambda
      "Thermal conductivity of antifreeze-water mixture";
  Real Pr
    "Prandtl number of antifreeze-water mixture";

equation
  phi = conPhi*time;
  X_a = AixLib.Media.Antifreeze.Functions.PropyleneGlycolWater.X_a_min+conX_a*time;

  X_a_phi = AixLib.Media.Antifreeze.Functions.PropyleneGlycolWater.volumeToMassFraction(
    T=T,
    phi=phi);

  d = AixLib.Media.Antifreeze.Functions.PropyleneGlycolWater.density_TX_a(
    T=T,
    X_a=X_a);
  eta = AixLib.Media.Antifreeze.Functions.PropyleneGlycolWater.dynamicViscosity_TX_a(
    T=T,
    X_a=X_a);
  Tf = AixLib.Media.Antifreeze.Functions.PropyleneGlycolWater.fusionTemperature_TX_a(
    T=T,
    X_a=X_a);
  cp = AixLib.Media.Antifreeze.Functions.PropyleneGlycolWater.specificHeatCapacityCp_TX_a(
    T=T,
    X_a=X_a);
  lambda = AixLib.Media.Antifreeze.Functions.PropyleneGlycolWater.thermalConductivity_TX_a(
    T=T,
    X_a=X_a);
  Pr = AixLib.Media.Antifreeze.Functions.PropyleneGlycolWater.prandtlNumber_TX_a(
    T=T,
    X_a=X_a);

  annotation(
    experiment(
      StopTime=1,
      Tolerance=1e-06),
    __Dymola_Commands(file="modelica://AixLib/Resources/Scripts/Dymola/Media/Antifreeze/Functions/Validation/PropyleneGlycolWater.mos"
        "Simulate and plot"),
    Documentation(info="<html>
<p>
Validation model for the functions of
<a href=\"modelica://AixLib.Media.Antifreeze.Functions.PropyleneGlycolWater\">
AixLib.Media.Antifreeze.Functions.PropyleneGlycolWater</a>.
The model plots the fluid properties for different volume and mass concentrations.
</p>
</html>", revisions="<html>
<ul>
<li>
October 9, 2026, by Michael Wetter:<br/>
Corrected call from
<code>EthyleneGlycolWater.prandtlNumber_TX_a</code> to
<code>PropyleneGlycolWater.prandtlNumber_TX_a</code>.<br/>
This is for
<a href=\"https://github.com/lbl-srg/modelica-buildings/issues/4772\">Buildings #4772</a>.
</li>
<li>
April 16, 2026, by Michael Wetter:<br/>
First implementation.<br/>
This is for
<a href=\"https://github.com/ibpsa/modelica-ibpsa/issues/2115\">#2115</a>.
</li>
</ul>
</html>"),  
   __Dymola_LockedEditing="Model from IBPSA");
end PropyleneGlycolWater;
