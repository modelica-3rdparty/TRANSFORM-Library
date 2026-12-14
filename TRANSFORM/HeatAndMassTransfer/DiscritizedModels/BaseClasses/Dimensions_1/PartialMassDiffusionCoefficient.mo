within TRANSFORM.HeatAndMassTransfer.DiscritizedModels.BaseClasses.Dimensions_1;
partial model PartialMassDiffusionCoefficient "Base class for trace substance diffusion coefficient models"
  replaceable package Material =
    TRANSFORM.Media.Interfaces.Solids.PartialAlloy
    "Material properties" annotation (choicesAllMatching=true,Dialog(tab="Internal Interface"));
  parameter Integer nVs[1](each min=1) = {1} "# of discrete volumes"
    annotation(Dialog(tab="Internal Interface"));
  parameter Integer nC = 1 "# of diffusive substances" annotation (Dialog(tab="Internal Interface"));
  // Inputs provided to the model
  input Material.ThermodynamicState states[nVs[1]]
    "Volume thermodynamic state"
    annotation (Dialog(group="Inputs",tab="Internal Interface"));
  input SI.Concentration Cs[nVs[1],nC] "Concentration in volumes"
    annotation (Dialog(group="Inputs", tab="Internal Interface"));
  input SI.Volume Vs[nVs[1]] "Volumes"
    annotation (Dialog(group="Inputs",tab="Internal Interface"));
  input SI.Area crossAreas_1[nVs[1]+1] "Area of the volume faces of dimension 1"
    annotation (Dialog(group="Inputs",tab="Internal Interface"));
  input SI.Length lengths_1[nVs[1]] "Length of each volume in dimension 1"
    annotation (Dialog(group="Inputs",tab="Internal Interface"));
  // Variables defined by model
  output SI.DiffusionCoefficient D_abs[nVs[1],nC] "Diffusion coefficient of each substance in each volume"
    annotation (Dialog(
      group="Outputs",
      tab="Internal Interface",
      enable=false));
  annotation (Icon(coordinateSystem(preserveAspectRatio=false), graphics={
          Bitmap(extent={{-120,-100},{120,100}}, fileName="modelica://TRANSFORM/Resources/Images/Icons/ClosureModel_Ngen.jpg")}),
                                                                 Diagram(
        coordinateSystem(preserveAspectRatio=false)));
end PartialMassDiffusionCoefficient;
