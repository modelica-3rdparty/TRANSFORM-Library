within TRANSFORM.HeatAndMassTransfer.DiscritizedModels.BaseClasses.Dimensions_3;
partial model PartialDistributedFlow
  "Base class for distributed 3-D flow models"
  replaceable package Material =
    TRANSFORM.Media.Interfaces.Solids.PartialAlloy
    "Material properties" annotation (choicesAllMatching=true,Dialog(tab="Internal Interface"));
  parameter Integer nVs[3](each min=1) = {1,1,1} "# of discrete volumes"
    annotation (Dialog(tab="Internal Interface"));
  parameter Integer nFM_1(min=1) = 1 "# of discrete flow models"
    annotation (Dialog(tab="Internal Interface"));
  parameter Integer nFM_2(min=1) = 1 "# of discrete flow models"
    annotation (Dialog(tab="Internal Interface"));
  parameter Integer nFM_3(min=1) = 1 "# of discrete flow models"
    annotation (Dialog(tab="Internal Interface"));
  parameter Boolean adiabaticDims[3]={false,false,false}
    "=true, toggle off conduction heat transfer in dimension {1,2,3}"
    annotation (Dialog(tab="Internal Interface"));
  // Inputs provided to the model
  input Material.ThermodynamicState states_1[nFM_1 + 1,nVs[2],nVs[3]]
    "Temperature at nodal interfaces"
    annotation (Dialog(group="Inputs",tab="Internal Interface"));
  input Material.ThermodynamicState states_2[nVs[1],nFM_2 + 1,nVs[3]]
    "Temperature at nodal interfaces"
    annotation (Dialog(group="Inputs",tab="Internal Interface"));
  input Material.ThermodynamicState states_3[nVs[1],nVs[2],nFM_3 + 1]
    "Temperature at nodal interfaces"
    annotation (Dialog(group="Inputs",tab="Internal Interface"));
  input SI.Area crossAreas_1[nFM_1,nVs[2],nVs[3]]
    "Cross sectional area of heat transfer"
    annotation (Dialog(group="Inputs",tab="Internal Interface"));
  input SI.Area crossAreas_2[nVs[1],nFM_2,nVs[3]]
    "Cross sectional area of heat transfer"
    annotation (Dialog(group="Inputs",tab="Internal Interface"));
  input SI.Area crossAreas_3[nVs[1],nVs[2],nFM_3]
    "Cross sectional area of heat transfer"
    annotation (Dialog(group="Inputs",tab="Internal Interface"));
  input SI.Length lengths_1[nFM_1,nVs[2],nVs[3]] "Length of heat transfer"
    annotation (Dialog(group="Inputs",tab="Internal Interface"));
  input SI.Length lengths_2[nVs[1],nFM_2,nVs[3]] "Length of heat transfer"
    annotation (Dialog(group="Inputs",tab="Internal Interface"));
  input SI.Length lengths_3[nVs[1],nVs[2],nFM_3] "Length of heat transfer"
    annotation (Dialog(group="Inputs",tab="Internal Interface"));
  // Used only by flow models that need the shape of each volume
  parameter Boolean exposeState_a1=true "= true if the states at face 1 of dimension 1 are exposed"
    annotation (Dialog(tab="Internal Interface"));
  parameter Boolean exposeState_b1=false "= true if the states at face [end] of dimension 1 are exposed"
    annotation (Dialog(tab="Internal Interface"));
  parameter Boolean exposeState_a2=true "= true if the states at face 1 of dimension 2 are exposed"
    annotation (Dialog(tab="Internal Interface"));
  parameter Boolean exposeState_b2=false "= true if the states at face [end] of dimension 2 are exposed"
    annotation (Dialog(tab="Internal Interface"));
  parameter Boolean exposeState_a3=true "= true if the states at face 1 of dimension 3 are exposed"
    annotation (Dialog(tab="Internal Interface"));
  parameter Boolean exposeState_b3=false "= true if the states at face [end] of dimension 3 are exposed"
    annotation (Dialog(tab="Internal Interface"));
  parameter Boolean closedDim_1[nVs[2],nVs[3]]=fill(false, nVs[2],nVs[3]) "= true if conduction along dimension 1 is closed on itself"
    annotation (Dialog(tab="Internal Interface"));
  input SI.Area faceAreas_1[nVs[1] + 1,nVs[2],nVs[3]]=fill(1, nVs[1] + 1,nVs[2],nVs[3]) "Area of the volume faces of dimension 1"
    annotation (Dialog(group="Inputs",tab="Internal Interface"));
  input SI.Length dlengths_1[nVs[1],nVs[2],nVs[3]]=fill(1, nVs[1],nVs[2],nVs[3]) "Length of each volume in dimension 1"
    annotation (Dialog(group="Inputs",tab="Internal Interface"));
  parameter Boolean closedDim_2[nVs[1],nVs[3]]=fill(false, nVs[1],nVs[3]) "= true if conduction along dimension 2 is closed on itself"
    annotation (Dialog(tab="Internal Interface"));
  input SI.Area faceAreas_2[nVs[1],nVs[2] + 1,nVs[3]]=fill(1, nVs[1],nVs[2] + 1,nVs[3]) "Area of the volume faces of dimension 2"
    annotation (Dialog(group="Inputs",tab="Internal Interface"));
  input SI.Length dlengths_2[nVs[1],nVs[2],nVs[3]]=fill(1, nVs[1],nVs[2],nVs[3]) "Length of each volume in dimension 2"
    annotation (Dialog(group="Inputs",tab="Internal Interface"));
  parameter Boolean closedDim_3[nVs[1],nVs[2]]=fill(false, nVs[1],nVs[2]) "= true if conduction along dimension 3 is closed on itself"
    annotation (Dialog(tab="Internal Interface"));
  input SI.Area faceAreas_3[nVs[1],nVs[2],nVs[3] + 1]=fill(1, nVs[1],nVs[2],nVs[3] + 1) "Area of the volume faces of dimension 3"
    annotation (Dialog(group="Inputs",tab="Internal Interface"));
  input SI.Length dlengths_3[nVs[1],nVs[2],nVs[3]]=fill(1, nVs[1],nVs[2],nVs[3]) "Length of each volume in dimension 3"
    annotation (Dialog(group="Inputs",tab="Internal Interface"));
  input SI.Volume Vs[nVs[1],nVs[2],nVs[3]]=fill(1, nVs[1],nVs[2],nVs[3]) "Volumes"
    annotation (Dialog(group="Inputs",tab="Internal Interface"));
  // Variables defined by model
  output SI.HeatFlowRate Q_flows_1[nFM_1,nVs[2],nVs[3]]
    "Heat flow rate across interfaces" annotation(Dialog(group="Outputs", tab="Internal Interface",enable=false));
  output SI.HeatFlowRate Q_flows_2[nVs[1],nFM_2,nVs[3]]
    "Heat flow rate across interfaces" annotation(Dialog(group="Outputs", tab="Internal Interface",enable=false));
  output SI.HeatFlowRate Q_flows_3[nVs[1],nVs[2],nFM_3]
    "Heat flow rate across interfaces" annotation(Dialog(group="Outputs", tab="Internal Interface",enable=false));
  SI.Temperature Ts_1[nFM_1 + 1,nVs[2],nVs[3]]
    "Temperature at nodal interfaces";
  SI.Temperature Ts_2[nVs[1],nFM_2 + 1,nVs[3]]
    "Temperature at nodal interfaces";
  SI.Temperature Ts_3[nVs[1],nVs[2],nFM_3 + 1]
    "Temperature at nodal interfaces";
  SI.ThermalConductivity lambdas_1[nFM_1 + 1,nVs[2],nVs[3]]
    "Thermal conductivity";
  SI.ThermalConductivity lambdas_2[nVs[1],nFM_2 + 1,nVs[3]]
    "Thermal conductivity";
  SI.ThermalConductivity lambdas_3[nVs[1],nVs[2],nFM_3 + 1]
    "Thermal conductivity";
equation
  Ts_1 = Material.temperature(states_1);
  Ts_2 = Material.temperature(states_2);
  Ts_3 = Material.temperature(states_3);
  lambdas_1 = Material.thermalConductivity(states_1);
  lambdas_2 = Material.thermalConductivity(states_2);
  lambdas_3 = Material.thermalConductivity(states_3);
  annotation (Documentation(info="<html>
</html>"), Icon(graphics={Bitmap(extent={{-114,-100},{114,100}}, fileName=
              "modelica://TRANSFORM/Resources/Images/Icons/FlowModel_dTdx.jpg")}));
end PartialDistributedFlow;
