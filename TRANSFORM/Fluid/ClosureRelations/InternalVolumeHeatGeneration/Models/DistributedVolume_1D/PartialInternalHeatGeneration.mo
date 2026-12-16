within TRANSFORM.Fluid.ClosureRelations.InternalVolumeHeatGeneration.Models.DistributedVolume_1D;
partial model PartialInternalHeatGeneration "Base model of heat generation in the fluid"
  replaceable package Medium = Modelica.Media.Water.StandardWater
    constrainedby Modelica.Media.Interfaces.PartialMedium "Medium properties"
    annotation (choicesAllMatching=true, Dialog(tab="Internal Interface"));
  parameter Integer nV(min=1) = 1 "# of discrete volumes"
    annotation(Dialog(tab="Internal Interface"));
  input Medium.ThermodynamicState[nV] states "Volume thermodynamic state"
    annotation (Dialog(tab="Internal Interface", group="Inputs"));
  input SI.Volume Vs[nV]
    "Fluid volumes, all parallel pipes together"
    annotation (Dialog(tab="Internal Interface", group="Inputs"));
  input SI.Diameter dimensions[nV]
    "Characteristic dimension (e.g. hydraulic diameter)"
    annotation (Dialog(tab="Internal Interface", group="Inputs"));
  input SI.Area crossAreas[nV] "Flow cross section of each volume, all parallel pipes together"
    annotation (Dialog(tab="Internal Interface", group="Inputs"));
  input SI.Length dlengths[nV]
    "Flow length of each volume"
    annotation (Dialog(tab="Internal Interface", group="Inputs"));
  // Variables defined by model
  output SI.HeatFlowRate Q_flows[nV] "Heat generated in each volume, all parallel pipes together" annotation (
      Dialog(
      group="Outputs",
      tab="Internal Interface",
      enable=false));
  annotation (Icon(coordinateSystem(preserveAspectRatio=false), graphics={
          Bitmap(extent={{-120,-100},{120,100}}, fileName="modelica://TRANSFORM/Resources/Images/Icons/ClosureModel_Qgen.jpg")}),
                                                                 Diagram(
        coordinateSystem(preserveAspectRatio=false)));
end PartialInternalHeatGeneration;
