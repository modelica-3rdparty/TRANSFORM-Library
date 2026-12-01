within TRANSFORM.Fluid.Pipes.Examples.FluidConduction;
model ClosedPipe_Test
  "Decay of a temperature step in a closed, adiabatic pipe of one, two and ten volumes"
  extends TRANSFORM.Icons.Example;
  package Medium = TRANSFORM.Media.Fluids.Sodium.ConstantPropertyLiquidSodium "Liquid sodium with constant properties";
  final parameter SI.ThermalConductivity k=Medium.lambda_const "Conductivity of the fluid";
  final parameter SI.Density d=Medium.d_const "Density of the fluid";
  final parameter SI.SpecificHeatCapacity cv=Medium.cv_const "Specific heat capacity of the closed pipe";
  parameter SI.Temperature T_warm=600 "Start temperature of the second half";
  parameter SI.Temperature T_cold=500 "Start temperature of the first half";
  parameter SI.AbsolutePressure p=1e5 "Pressure";
  parameter SI.Length length=0.3 "Length of the pipe";
  parameter SI.Area crossArea=0.3 "Cross-sectional area";
  parameter SI.PressureDifference dp_nominal=10 "Nominal pressure loss";
  parameter SI.MassFlowRate m_flow_nominal=0.1 "Mass flow rate for dp_nominal";
  final parameter Real shape_1[10]={cos(Modelica.Constants.pi*(i - 0.5)/10) for i in 1:10}
    "Temperature shape of the slowest mode, ten volumes";
  final parameter Real shape_3[10]={cos(3*Modelica.Constants.pi*(i - 0.5)/10) for i in 1:10}
    "Temperature shape of the second odd mode, ten volumes";
  final parameter SI.Frequency rate_1=k/(d*cv)*2*(1 - cos(Modelica.Constants.pi/10))/(length/10)^2
    "Decay rate of the slowest mode, ten volumes";
  final parameter SI.Frequency rate_3=k/(d*cv)*2*(1 - cos(3*Modelica.Constants.pi/10))/(length/10)^2
    "Decay rate of the second odd mode, ten volumes";
  final parameter SI.Frequency rate_2volumes=k/(d*cv)*2/(length/2)^2 "Decay rate, two volumes";
  SItf.NonDim amplitude_1=(pipe_10.mediums.T*shape_1)/((T_warm - T_cold)*sum(shape_1[6:10]))
    "Slowest mode over its start value, ten volumes";
  SItf.NonDim amplitude_3=(pipe_10.mediums.T*shape_3)/((T_warm - T_cold)*sum(shape_3[6:10]))
    "Second odd mode over its start value, ten volumes";
  SItf.NonDim amplitude_2volumes=(pipe_2.mediums[2].T - pipe_2.mediums[1].T)/(T_warm - T_cold)
    "Temperature difference over its start value, two volumes";
  SItf.NonDim energyError=(sum(pipe_10.Us) - d*crossArea*length*cv*((T_warm + T_cold)/2 - Medium.T0))/(d*crossArea
      *length*cv*(T_warm - T_cold)/2)
    "Change of the internal energy of the pipe of ten volumes over that of one half's temperature rise";
  TRANSFORM.Fluid.Pipes.GenericPipe_MultiTransferSurface pipe_1(
    redeclare package Medium = Medium,
    redeclare model Geometry =
        TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D.StraightPipe (
        nV=1,
        crossArea=crossArea,
        dimension=0.5,
        length=length),
    redeclare model FlowModel =
        TRANSFORM.Fluid.ClosureRelations.PressureLoss.Models.DistributedPipe_1D.Nominal_Linear (dp_nominal=dp_nominal, m_flow_nominal=m_flow_nominal),
    redeclare model FluidConduction =
        TRANSFORM.Fluid.ClosureRelations.FluidConduction.Models.DistributedVolume_1D.Conduction,
    exposeState_a=false,
    exposeState_b=true,
    p_a_start=p,
    p_b_start=p,
    T_a_start=T_cold,
    energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial) "One volume, nothing to exchange heat with"
    annotation (Placement(transformation(extent={{-20,20},{20,60}})));
  TRANSFORM.Fluid.Pipes.GenericPipe_MultiTransferSurface pipe_2(
    redeclare package Medium = Medium,
    redeclare model Geometry =
        TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D.StraightPipe (
        nV=2,
        crossArea=crossArea,
        dimension=0.5,
        length=length),
    redeclare model FlowModel =
        TRANSFORM.Fluid.ClosureRelations.PressureLoss.Models.DistributedPipe_1D.Nominal_Linear (dp_nominal=dp_nominal, m_flow_nominal=m_flow_nominal),
    redeclare model FluidConduction =
        TRANSFORM.Fluid.ClosureRelations.FluidConduction.Models.DistributedVolume_1D.Conduction,
    exposeState_a=false,
    exposeState_b=true,
    p_a_start=p,
    p_b_start=p,
    T_a_start=T_cold,
    T_b_start=T_warm,
    energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial) "Two volumes"
    annotation (Placement(transformation(extent={{-20,-20},{20,20}})));
  TRANSFORM.Fluid.Pipes.GenericPipe_MultiTransferSurface pipe_10(
    redeclare package Medium = Medium,
    redeclare model Geometry =
        TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D.StraightPipe (
        nV=10,
        crossArea=crossArea,
        dimension=0.5,
        length=length),
    redeclare model FlowModel =
        TRANSFORM.Fluid.ClosureRelations.PressureLoss.Models.DistributedPipe_1D.Nominal_Linear (dp_nominal=dp_nominal, m_flow_nominal=m_flow_nominal),
    redeclare model FluidConduction =
        TRANSFORM.Fluid.ClosureRelations.FluidConduction.Models.DistributedVolume_1D.Conduction,
    exposeState_a=false,
    exposeState_b=true,
    p_a_start=p,
    p_b_start=p,
    Ts_start=cat(1, fill(T_cold, 5), fill(T_warm, 5)),
    energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial) "Ten volumes"
    annotation (Placement(transformation(extent={{-20,-60},{20,-20}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT boundary_1(
    redeclare package Medium = Medium,
    p=p,
    T=T_cold,
    nPorts=1) "Sets the pressure; the other end is closed, so nothing flows"
    annotation (Placement(transformation(extent={{-80,30},{-60,50}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT boundary_2(
    redeclare package Medium = Medium,
    p=p,
    T=T_cold,
    nPorts=1) "Sets the pressure; the other end is closed, so nothing flows"
    annotation (Placement(transformation(extent={{-80,-10},{-60,10}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT boundary_10(
    redeclare package Medium = Medium,
    p=p,
    T=T_cold,
    nPorts=1) "Sets the pressure; the other end is closed, so nothing flows"
    annotation (Placement(transformation(extent={{-80,-50},{-60,-30}})));
  inner TRANSFORM.Fluid.SystemTF systemTF
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(
    n=5,
    x={amplitude_1,amplitude_3,amplitude_2volumes,pipe_1.mediums[1].T,energyError},
    x_reference={exp(-rate_1*time),exp(-rate_3*time),exp(-rate_2volumes*time),T_cold,0})
    annotation (Placement(transformation(extent={{-100,80},{-80,100}})));
equation
  connect(pipe_1.port_a, boundary_1.ports[1])
    annotation (Line(points={{-20,40},{-60,40}}, color={0,127,255}));
  connect(pipe_2.port_a, boundary_2.ports[1])
    annotation (Line(points={{-20,0},{-60,0}}, color={0,127,255}));
  connect(pipe_10.port_a, boundary_10.ports[1])
    annotation (Line(points={{-20,-40},{-60,-40}}, color={0,127,255}));
  annotation (experiment(StopTime=300, Tolerance=1e-09), Documentation(info="<html>
<p>Adiabatic pipes of sodium, closed at one end, the second half warm and the first half cold. Nothing flows, so the temperatures even out only by the conduction in the fluid between the volumes. The pipes have the same size but one, two and ten volumes; the pipe of one volume has no neighboring volumes and keeps its temperature.</p>
<h4>What to look at</h4>
<p>The temperatures of <code>n</code> equal volumes are a sum of modes <code>cos(j*pi*(i - 1/2)/n)</code> over the volumes <code>i</code>, and each mode <code>j</code> decays by itself at the rate <code>k/(d*cv)*2*(1 - cos(j*pi/n))/dz^2</code>, with the volume length <code>dz</code>. <code>amplitude_1</code> and <code>amplitude_3</code> are the modes 1 and 3 of the pipe of ten volumes and <code>amplitude_2volumes</code> the difference of the two temperatures of the pipe of two. <code>cv</code> appears because the mass of each volume is constant and nothing flows. <code>energyError</code> is the change of the internal energy.</p>
<h4>Expected results</h4>
<table border=\"1\" cellspacing=\"0\" cellpadding=\"2\">
<tr><th>Quantity</th><th>Variable</th><th>Reference</th></tr>
<tr><td>Slowest mode over its start value, ten volumes</td><td><code>amplitude_1</code></td><td><code>exp(-rate_1*time)</code></td></tr>
<tr><td>Second odd mode over its start value, ten volumes</td><td><code>amplitude_3</code></td><td><code>exp(-rate_3*time)</code></td></tr>
<tr><td>Temperature difference over its start value, two volumes</td><td><code>amplitude_2volumes</code></td><td><code>exp(-rate_2volumes*time)</code></td></tr>
<tr><td>Temperature, one volume</td><td><code>pipe_1.mediums[1].T</code></td><td><code>T_cold</code></td></tr>
<tr><td>Change of the internal energy, ten volumes</td><td><code>energyError</code></td><td>0</td></tr>
</table>
</html>"));
end ClosedPipe_Test;
