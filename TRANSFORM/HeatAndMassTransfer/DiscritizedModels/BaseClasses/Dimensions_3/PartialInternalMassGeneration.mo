within TRANSFORM.HeatAndMassTransfer.DiscritizedModels.BaseClasses.Dimensions_3;
partial model PartialInternalMassGeneration "Base class for internal trace substance generation models"
  replaceable package Material =
    TRANSFORM.Media.Interfaces.Solids.PartialAlloy
    "Material properties" annotation (choicesAllMatching=true,Dialog(tab="Internal Interface"));
  parameter Integer nVs[3](each min=1) = {1,1,1} "# of discrete volumes"
    annotation(Dialog(tab="Internal Interface"));
  parameter Integer nC = 1 "# of diffusive substances" annotation (Dialog(tab="Internal Interface"));
  // Inputs provided to the model
  input Material.ThermodynamicState states[nVs[1],nVs[2],nVs[3]]
    "Volume thermodynamic state"
    annotation (Dialog(group="Inputs",tab="Internal Interface"));
  input SI.Concentration Cs[nVs[1],nVs[2],nVs[3],nC] "Concentration in volumes"
    annotation (Dialog(group="Inputs", tab="Internal Interface"));
  input SI.Volume Vs[nVs[1],nVs[2],nVs[3]] "Volumes, all parallel components together"
    annotation (Dialog(group="Inputs",tab="Internal Interface"));
  input SI.Area crossAreas_1[nVs[1]+1,nVs[2],nVs[3]] "Area of the volume faces of dimension 1, all parallel components together"
    annotation (Dialog(group="Inputs",tab="Internal Interface"));
  input SI.Area crossAreas_2[nVs[1],nVs[2]+1,nVs[3]] "Area of the volume faces of dimension 2, all parallel components together"
    annotation (Dialog(group="Inputs",tab="Internal Interface"));
  input SI.Area crossAreas_3[nVs[1],nVs[2],nVs[3]+1] "Area of the volume faces of dimension 3, all parallel components together"
    annotation (Dialog(group="Inputs",tab="Internal Interface"));
  input SI.Length lengths_1[nVs[1],nVs[2],nVs[3]] "Length of each volume in dimension 1"
    annotation (Dialog(group="Inputs",tab="Internal Interface"));
  input SI.Length lengths_2[nVs[1],nVs[2],nVs[3]] "Length of each volume in dimension 2"
    annotation (Dialog(group="Inputs",tab="Internal Interface"));
  input SI.Length lengths_3[nVs[1],nVs[2],nVs[3]] "Length of each volume in dimension 3"
    annotation (Dialog(group="Inputs",tab="Internal Interface"));
  // Variables defined by model
  output SI.MolarFlowRate n_flows[nVs[1],nVs[2],nVs[3],nC] "Molar generation rate in each volume, all parallel components together"
    annotation (Dialog(
      group="Outputs",
      tab="Internal Interface",
      enable=false));
  annotation (Icon(coordinateSystem(preserveAspectRatio=false), graphics={
          Bitmap(extent={{-120,-100},{120,100}}, fileName="modelica://TRANSFORM/Resources/Images/Icons/ClosureModel_Qgen.jpg")}),
                                                                 Diagram(
        coordinateSystem(preserveAspectRatio=false)));
end PartialInternalMassGeneration;
