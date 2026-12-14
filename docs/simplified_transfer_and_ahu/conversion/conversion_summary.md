### Conversion script (5 of 5 changes not covered)

The public interface of AixLib changed compared to `main`: models of users may need to be converted.

**Draft of the conversion script**: https://rwth-ebc.github.io/AixLib/simplified_transfer_and_ahu/conversion/ConvertAixLib_from_3.0.1_to_3.1.0_draft.mos. Check it, decide the `TODO` lines and add the lines to `AixLib/Resources/Scripts/ConvertAixLib_from_3.0.1_to_3.1.0.mos`.

Add to the conversion annotation of `AixLib/package.mo`:

```modelica
from(version="3.0.1", to="3.1.0",
  script="modelica://AixLib/Resources/Scripts/ConvertAixLib_from_3.0.1_to_3.1.0.mos")
```

| Class | Change | In the conversion script |
|---|---|---|
| `AixLib.Utilities.Sources.HeaterCooler.PartialHeaterCooler` | class removed | ⚠️ decide |
| `AixLib.Utilities.Sources.HeaterCooler.PartialHeaterCoolerPI` | class removed | ⚠️ decide |
| `AixLib.Airflow.AirHandlingUnit.ModularAirHandlingUnit.ModularAHU` | parameter removed: TSteam | draft |
| `AixLib.ThermalZones.ReducedOrder.Multizone.MultizoneEquipped` | parameter removed: HRS | draft |
| `AixLib.ThermalZones.ReducedOrder.Multizone.MultizoneEquipped` | parameter removed: sampleRateAHU | draft |

<details><summary>Draft</summary>

```modelica
// Draft of the conversion script ConvertAixLib_from_3.0.1_to_3.1.0.mos
// created by the CI (ModelicaPyCI.structure.conversion_check) from the changes compared to main (3.0.1).
// Check every line, decide the TODOs and remove them, then save it as
// AixLib/Resources/Scripts/ConvertAixLib_from_3.0.1_to_3.1.0.mos (or add the lines to it) and add
// from(version="3.0.1", to="3.1.0",   script="modelica://AixLib/Resources/Scripts/ConvertAixLib_from_3.0.1_to_3.1.0.mos")
// to the conversion annotation of AixLib/package.mo.

convertClear();

// TODO AixLib.Utilities.Sources.HeaterCooler.PartialHeaterCooler was removed. Users that use or extend it need a replacement:
//   keep it in AixLib.Obsolete with annotation(obsolete=...) and
//   convertClass("AixLib.Utilities.Sources.HeaterCooler.PartialHeaterCooler", "AixLib.Obsolete.Utilities.Sources.HeaterCooler.PartialHeaterCooler");

// TODO AixLib.Utilities.Sources.HeaterCooler.PartialHeaterCoolerPI was removed. Users that use or extend it need a replacement:
//   keep it in AixLib.Obsolete with annotation(obsolete=...) and
//   convertClass("AixLib.Utilities.Sources.HeaterCooler.PartialHeaterCoolerPI", "AixLib.Obsolete.Utilities.Sources.HeaterCooler.PartialHeaterCoolerPI");

// TODO AixLib.Airflow.AirHandlingUnit.ModularAirHandlingUnit.ModularAHU: parameter TSteam removed, its modifiers are dropped. Check the behaviour.
convertModifiers("AixLib.Airflow.AirHandlingUnit.ModularAirHandlingUnit.ModularAHU", {"TSteam"}, fill("",0), true);

// TODO AixLib.ThermalZones.ReducedOrder.Multizone.MultizoneEquipped: parameter HRS removed, its modifiers are dropped. Check the behaviour.
convertModifiers("AixLib.ThermalZones.ReducedOrder.Multizone.MultizoneEquipped", {"HRS"}, fill("",0), true);

// TODO AixLib.ThermalZones.ReducedOrder.Multizone.MultizoneEquipped: parameter sampleRateAHU removed, its modifiers are dropped. Check the behaviour.
convertModifiers("AixLib.ThermalZones.ReducedOrder.Multizone.MultizoneEquipped", {"sampleRateAHU"}, fill("",0), true);

```

</details>

<sub>Found with a simple parser (no Modelica tool): check the draft, and also changes it cannot see, e.g. a changed meaning of parameters. A change that needs no conversion is marked as handled by a comment in the script with the class in quotes and the name, e.g. <code>// "AixLib.A.B" u: no conversion needed</code>.</sub>
