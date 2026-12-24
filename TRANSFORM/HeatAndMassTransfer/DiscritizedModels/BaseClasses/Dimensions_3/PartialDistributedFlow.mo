within TRANSFORM.HeatAndMassTransfer.DiscritizedModels.BaseClasses.Dimensions_3;
partial model PartialDistributedFlow
  "Base class for distributed 3-D flow models"
  replaceable package Material =
    TRANSFORM.Media.Interfaces.Solids.PartialAlloy
    "Material properties" annotation (choicesAllMatching=true,Dialog(tab="Internal Interface"));
  parameter Integer nVs[3](each min=1) = {1,1,1} "# of discrete volumes"
    annotation (Dialog(tab="Internal Interface"));
  parameter Integer nFM_1(min=1) = 1 "# of flow models in dimension 1"
    annotation (Dialog(tab="Internal Interface"));
  parameter Integer nFM_2(min=1) = 1 "# of flow models in dimension 2"
    annotation (Dialog(tab="Internal Interface"));
  parameter Integer nFM_3(min=1) = 1 "# of flow models in dimension 3"
    annotation (Dialog(tab="Internal Interface"));
  parameter Boolean adiabaticDims[3]={false,false,false}
    "= true to turn off conduction along dimension {1,2,3}"
    annotation (Dialog(tab="Internal Interface"));
  // Inputs provided to the model
  input Material.ThermodynamicState states_1[nFM_1 + 1,nVs[2],nVs[3]]
    "Material state at nodal interfaces in dimension 1"
    annotation (Dialog(group="Inputs",tab="Internal Interface"));
  input Material.ThermodynamicState states_2[nVs[1],nFM_2 + 1,nVs[3]]
    "Material state at nodal interfaces in dimension 2"
    annotation (Dialog(group="Inputs",tab="Internal Interface"));
  input Material.ThermodynamicState states_3[nVs[1],nVs[2],nFM_3 + 1]
    "Material state at nodal interfaces in dimension 3"
    annotation (Dialog(group="Inputs",tab="Internal Interface"));
  input SI.Area crossAreas_1[nFM_1,nVs[2],nVs[3]]
    "Cross sectional area for conduction in dimension 1"
    annotation (Dialog(group="Inputs",tab="Internal Interface"));
  input SI.Area crossAreas_2[nVs[1],nFM_2,nVs[3]]
    "Cross sectional area for conduction in dimension 2"
    annotation (Dialog(group="Inputs",tab="Internal Interface"));
  input SI.Area crossAreas_3[nVs[1],nVs[2],nFM_3]
    "Cross sectional area for conduction in dimension 3"
    annotation (Dialog(group="Inputs",tab="Internal Interface"));
  input SI.Length lengths_1[nFM_1,nVs[2],nVs[3]] "Conduction length in dimension 1"
    annotation (Dialog(group="Inputs",tab="Internal Interface"));
  input SI.Length lengths_2[nVs[1],nFM_2,nVs[3]] "Conduction length in dimension 2"
    annotation (Dialog(group="Inputs",tab="Internal Interface"));
  input SI.Length lengths_3[nVs[1],nVs[2],nFM_3] "Conduction length in dimension 3"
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
  input SI.Area faceAreas_1[nVs[1] + 1,nVs[2],nVs[3]]=fill(-1, nVs[1] + 1,nVs[2],nVs[3]) "Area of the volume faces of dimension 1"
    annotation (Dialog(group="Inputs",tab="Internal Interface"));
  input SI.Length dlengths_1[nVs[1],nVs[2],nVs[3]]=fill(-1, nVs[1],nVs[2],nVs[3]) "Length of each volume in dimension 1"
    annotation (Dialog(group="Inputs",tab="Internal Interface"));
  parameter Boolean closedDim_2[nVs[1],nVs[3]]=fill(false, nVs[1],nVs[3]) "= true if conduction along dimension 2 is closed on itself"
    annotation (Dialog(tab="Internal Interface"));
  input SI.Area faceAreas_2[nVs[1],nVs[2] + 1,nVs[3]]=fill(-1, nVs[1],nVs[2] + 1,nVs[3]) "Area of the volume faces of dimension 2"
    annotation (Dialog(group="Inputs",tab="Internal Interface"));
  input SI.Length dlengths_2[nVs[1],nVs[2],nVs[3]]=fill(-1, nVs[1],nVs[2],nVs[3]) "Length of each volume in dimension 2"
    annotation (Dialog(group="Inputs",tab="Internal Interface"));
  parameter Boolean closedDim_3[nVs[1],nVs[2]]=fill(false, nVs[1],nVs[2]) "= true if conduction along dimension 3 is closed on itself"
    annotation (Dialog(tab="Internal Interface"));
  input SI.Area faceAreas_3[nVs[1],nVs[2],nVs[3] + 1]=fill(-1, nVs[1],nVs[2],nVs[3] + 1) "Area of the volume faces of dimension 3"
    annotation (Dialog(group="Inputs",tab="Internal Interface"));
  input SI.Length dlengths_3[nVs[1],nVs[2],nVs[3]]=fill(-1, nVs[1],nVs[2],nVs[3]) "Length of each volume in dimension 3"
    annotation (Dialog(group="Inputs",tab="Internal Interface"));
  input SI.Volume Vs[nVs[1],nVs[2],nVs[3]]=fill(-1, nVs[1],nVs[2],nVs[3]) "Volumes"
    annotation (Dialog(group="Inputs",tab="Internal Interface"));
  // Variables defined by model
  output SI.HeatFlowRate Q_flows_1[nFM_1,nVs[2],nVs[3]]
    "Heat flow rates across interfaces in dimension 1" annotation(Dialog(group="Outputs", tab="Internal Interface",enable=false));
  output SI.HeatFlowRate Q_flows_2[nVs[1],nFM_2,nVs[3]]
    "Heat flow rates across interfaces in dimension 2" annotation(Dialog(group="Outputs", tab="Internal Interface",enable=false));
  output SI.HeatFlowRate Q_flows_3[nVs[1],nVs[2],nFM_3]
    "Heat flow rates across interfaces in dimension 3" annotation(Dialog(group="Outputs", tab="Internal Interface",enable=false));
  SI.Temperature Ts_1[nFM_1 + 1,nVs[2],nVs[3]]
    "Temperature at nodal interfaces in dimension 1";
  SI.Temperature Ts_2[nVs[1],nFM_2 + 1,nVs[3]]
    "Temperature at nodal interfaces in dimension 2";
  SI.Temperature Ts_3[nVs[1],nVs[2],nFM_3 + 1]
    "Temperature at nodal interfaces in dimension 3";
  SI.ThermalConductivity lambdas_1[nFM_1 + 1,nVs[2],nVs[3]]
    "Thermal conductivity at nodal interfaces in dimension 1";
  SI.ThermalConductivity lambdas_2[nVs[1],nFM_2 + 1,nVs[3]]
    "Thermal conductivity at nodal interfaces in dimension 2";
  SI.ThermalConductivity lambdas_3[nVs[1],nVs[2],nFM_3 + 1]
    "Thermal conductivity at nodal interfaces in dimension 3";
equation
  Ts_1 = Material.temperature(states_1);
  Ts_2 = Material.temperature(states_2);
  Ts_3 = Material.temperature(states_3);
  lambdas_1 = Material.thermalConductivity(states_1);
  lambdas_2 = Material.thermalConductivity(states_2);
  lambdas_3 = Material.thermalConductivity(states_3);
  annotation (Documentation(info="<html>
<p>Base class of the flow models that <code>Conduction_3D</code> uses as <code>ConductionModel</code>. A flow model gives <code>Q_flows_*</code>, the heat flow rates between neighboring nodes, positive in the direction of the dimension. The nodes are the volumes and, where the state of an end volume is not exposed, the port.</p>
<h4>Inputs for the shape of the volumes</h4>
<ul>
<li><code>exposeState_a*</code>, <code>exposeState_b*</code>: which end states the ports expose. They decide which face each flow rate crosses, and whether the state of an end volume is at the face.</li>
<li><code>closedDim_*</code>: whether the dimension closes on itself, so that the last volume is next to the first, or runs from pole to pole of a sphere. In the second case the faces at its ends have no area.</li>
<li><code>faceAreas_*</code> [m2]: area of every volume face of a dimension, the two end faces included.</li>
<li><code>dlengths_*</code> [m]: length of each volume in a dimension.</li>
<li><code>Vs</code> [m3]: volumes.</li>
</ul>
<p><code>ForwardDifference_1O</code> does not use them. <code>ParabolicFlux</code> does, and stops with a message if they are not given: the defaults of -1 for the areas, lengths and volumes cannot be real.</p>
<h4>A flow model of your own</h4>
<ul>
<li>Extend this class and define <code>Q_flows_*</code>. <code>Conduction_3D</code> sets all inputs and parameters.</li>
<li>It need not use the shape inputs. If it does and may be used outside <code>Conduction_3D</code>, it should check that they were given, for example that <code>Vs</code> is greater than zero.</li>
<li>It must not declare one of these names again. A flow model that does not extend this class must declare all of them, because <code>Conduction_3D</code> sets them.</li>
</ul>
</html>"), Icon(graphics={Bitmap(extent={{-114,-100},{114,100}}, fileName=
              "modelica://TRANSFORM/Resources/Images/Icons/FlowModel_dTdx.jpg")}));
end PartialDistributedFlow;
