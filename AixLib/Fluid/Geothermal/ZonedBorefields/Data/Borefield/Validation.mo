within AixLib.Fluid.Geothermal.ZonedBorefields.Data.Borefield;
record Validation "Borefield data record for the validation models"
  extends AixLib.Fluid.Geothermal.ZonedBorefields.Data.Borefield.Template(
    filDat =
        AixLib.Fluid.Geothermal.ZonedBorefields.Data.Filling.Bentonite(),
    soiDat = AixLib.Fluid.Geothermal.ZonedBorefields.Data.Soil.SandStone(),
    conDat =
        AixLib.Fluid.Geothermal.ZonedBorefields.Data.Configuration.Validation());

  annotation(
    defaultComponentPrefixes = "parameter",
    defaultComponentName = "borFieDat",
    Documentation(
      info = "<html>
<p>
This record presents an example on how to define borefield records
using the template in
<a href=\"modelica://AixLib.Fluid.Geothermal.ZonedBorefields.Data.Borefield.Template\">
AixLib.Fluid.Geothermal.ZonedBorefields.Data.Borefield.Template</a>.
</p>
</html>",
revisions="<html>
<ul>
<li>
May 2024, by Massimo Cimmino:<br/>
First implementation.
</li>
</ul>
</html>"),  
   __Dymola_LockedEditing="Model from IBPSA");
end Validation;
