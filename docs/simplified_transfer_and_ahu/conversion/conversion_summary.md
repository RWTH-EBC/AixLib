### Conversion script: all 8 changes handled ✅

Changes of the public interface compared to `main` that can break models of users. Each one needs a command in `AixLib/Resources/Scripts/ConvertAixLib_from_3.0.1_to_3.1.0.mos` that converts these models, or a comment there that explains how to adapt them manually.

| Class | Change | Status |
|---|---|---|
| `AixLib.Utilities.Sources.HeaterCooler.PartialHeaterCooler` | class removed | 📝 documented, adapt manually |
| `AixLib.Utilities.Sources.HeaterCooler.PartialHeaterCoolerPI` | class removed | 📝 documented, adapt manually |
| `AixLib.Airflow.AirHandlingUnit.ModularAirHandlingUnit.ModularAHU` | default of replaceable changed (behaviour): humidifier: AixLib.Airflow.AirHandlingUnit.ModularAirHandlingUnit.Components.SteamHumidifier -> AixLib.Airflow.AirHandlingUnit.ModularAirHandlingUnit.Components.SprayHumidifier | 📝 documented, adapt manually |
| `AixLib.ThermalZones.ReducedOrder.Multizone.MultizoneEquipped` | constraining class of replaceable changed: AHUMod: AixLib.Airflow.AirHandlingUnit.BaseClasses.PartialAHU -> AixLib.Airflow.AirHandlingUnit.ModularAirHandlingUnit.BaseClasses.PartialModularAHU | 📝 documented, adapt manually |
| `AixLib.ThermalZones.ReducedOrder.Multizone.MultizoneEquipped` | default of replaceable changed (behaviour): AHUMod: AixLib.Airflow.AirHandlingUnit.AHU -> AixLib.Airflow.AirHandlingUnit.ModularAirHandlingUnit.ModularAHU | 📝 documented, adapt manually |
| `AixLib.Airflow.AirHandlingUnit.ModularAirHandlingUnit.ModularAHU` | parameter removed: TSteam | ✅ converted |
| `AixLib.ThermalZones.ReducedOrder.Multizone.MultizoneEquipped` | parameter removed: HRS | ✅ converted |
| `AixLib.ThermalZones.ReducedOrder.Multizone.MultizoneEquipped` | parameter removed: sampleRateAHU | ✅ converted |

<sub>✅ converted: a command in the script names the class (in quotes) and, for an element, its name. 📝 documented: a comment names the full class name and the element, for changes that cannot be converted or need none. Found with a simple parser (no Modelica tool): changes it cannot see, e.g. a changed meaning or default value of a parameter, still need a check.</sub>
