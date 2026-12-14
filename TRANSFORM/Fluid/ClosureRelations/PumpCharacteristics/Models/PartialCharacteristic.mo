within TRANSFORM.Fluid.ClosureRelations.PumpCharacteristics.Models;
partial model PartialCharacteristic "Base model for pump characteristics"
  replaceable package Medium =
      Modelica.Media.Interfaces.PartialMedium
    "Medium in the component" annotation (Dialog(tab="Internal Interface"));
  input Medium.ThermodynamicState state "Thermodynamic state"
    annotation (Dialog(tab="Internal Interface", group="Inputs"));
  input SI.VolumeFlowRate V_flow(start=V_flow_start) "Volume flow rate of one pump"
    annotation (Dialog(tab="Internal Interface", group="Inputs"));
  input Modelica.Units.NonSI.AngularVelocity_rpm N "Pump speed"
    annotation (Dialog(tab="Internal Interface", group="Inputs"));
  input SI.Length diameter "Impeller diameter"
    annotation (Dialog(tab="Internal Interface", group="Inputs"));
  parameter Modelica.Units.NonSI.AngularVelocity_rpm N_nominal
    "Pump speed" annotation (Dialog(tab="Internal Interface", group="Nominal Operating Parameters"));
  parameter SI.Length diameter_nominal "Impeller diameter" annotation (Dialog(
        tab="Internal Interface", group="Nominal Operating Parameters"));
  parameter SI.VolumeFlowRate V_flow_nominal "Nominal volume flow rate"
    annotation (Dialog(tab="Internal Interface", group="Nominal Operating Parameters"));
  parameter SI.VolumeFlowRate V_flow_start "Start volume flow rate"
    annotation (Dialog(tab="Internal Interface", group="Initialization"));
  parameter TRANSFORM.Fluid.Types.ImpellerScaling impellerScaling=
    TRANSFORM.Fluid.Types.ImpellerScaling.Similar
    "Affinity law for a diameter other than diameter_nominal" annotation (Evaluate=true,
      Dialog(tab="Internal Interface", group="Nominal Operating Parameters"));
protected
  final parameter Real n_D=if impellerScaling == TRANSFORM.Fluid.Types.ImpellerScaling.Similar
       then 3 else 1
    "Exponent of diameter/diameter_nominal in the flow affinity law (power: n_D + 2)";
public
  SItf.NonDim affinityLaw "Affinity law factor on the curve value";
  annotation (Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)));
end PartialCharacteristic;
