within TRANSFORM.Fluid.Machines;
model Pump_Controlled
  extends BaseClasses.PartialPump_nom;

  parameter String controlType="RPM" annotation (Dialog(group="Inputs Control Setting"),
      choices(
      choice="RPM",
      choice="m_flow",
      choice="pressure_a",
      choice="pressure_b",
      choice="dp"));

  parameter Boolean use_port=false "=true to toggle port for control signal"
    annotation (Dialog(group="Inputs Control Setting"));
  parameter Real k_inputSignal=1.0 "Input signal scaler (k*inputSignal)"
    annotation (Dialog(group="Inputs Control Setting", enable=use_port));
  input Modelica.Units.NonSI.AngularVelocity_rpm N_input=N_nominal
    "Set rotational speed" annotation (Dialog(group="Inputs Control Setting",
        enable=if controlType == "RPM" and use_port == false then true else false));
  input SI.MassFlowRate m_flow_input=m_flow_nominal
    "Set per pump mass flow rate" annotation (Dialog(group="Inputs Control Setting",
        enable=if controlType == "m_flow" and use_port == false then true else false));
  input SI.Pressure p_input=if controlType == "pressure_a" then p_a_start else p_b_start
    "Set pressure at port_a (pressure_a) or port_b (pressure_b)" annotation (Dialog(group="Inputs Control Setting",
        enable=(controlType == "pressure_a" or controlType == "pressure_b") and use_port == false));
  input SI.PressureDifference dp_input=dp_nominal "Set pressure rise"
    annotation (Dialog(group="Inputs Control Setting", enable=if controlType == "dp"
           and use_port == false then true else false));

  Modelica.Blocks.Interfaces.RealInput inputSignal if use_port annotation (
      Placement(transformation(
        extent={{-20,-20},{20,20}},
        rotation=-90,
        origin={0,80}), iconTransformation(
        extent={{-10,-10},{10,10}},
        rotation=-90,
        origin={0,70})));

protected
  Modelica.Blocks.Interfaces.RealInput inputSignal_int;

equation
  connect(inputSignal_int, inputSignal);
  if not use_port then
    inputSignal_int = 0;
  end if;
  if use_port then
    if controlType == "RPM" then
      N = max(inputSignal_int*k_inputSignal, 1e-3);
    elseif controlType == "m_flow" then
      m_flow = inputSignal_int*k_inputSignal;
    elseif controlType == "pressure_a" then
      port_a.p = inputSignal_int*k_inputSignal;
    elseif controlType == "pressure_b" then
      port_b.p = inputSignal_int*k_inputSignal;
    elseif controlType == "dp" then
      dp = inputSignal_int*k_inputSignal;
    end if;
  else
    if controlType == "RPM" then
      N = max(N_input, 1e-3);
    elseif controlType == "m_flow" then
      m_flow = m_flow_input;
    elseif controlType == "pressure_a" then
      port_a.p = p_input;
    elseif controlType == "pressure_b" then
      port_b.p = p_input;
    elseif controlType == "dp" then
      dp = dp_input;
    end if;
  end if;
  annotation (
    defaultComponentName="pump",
    Icon(coordinateSystem(preserveAspectRatio=false)),
    Diagram(coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>A <code>diameter</code> other than <code>diameter_nominal</code> follows <code>impellerScaling</code>: with <code>Similar</code> (default) it is a geometrically similar pump, flow ~ D<sup>3</sup>, head ~ D<sup>2</sup>, power ~ D<sup>5</sup>; with <code>Trimmed</code> it is the same pump with its impeller cut down, flow ~ D, head ~ D<sup>2</sup>, power ~ D<sup>3</sup> and the same efficiency. The trimming law is an approximation for small cuts; where the manufacturer gives a curve for the trimmed diameter, that curve is more accurate.</p>
<p>By default (<code>V = 0</code>) the pump holds no fluid. With an efficiency characteristic the enthalpy rise follows from the efficiency; it stays finite only where that efficiency is above 0, and the quadratic efficiency curves give 0 at zero flow by default. With <code>use_powerCharacteristic = true</code> it is regularized below <code>m_flow_small</code> (by default 1 % of <code>m_flow_nominal</code>), so that zero flow or zero speed does not stop a simulation; the outlet temperature there is not physical, and <code>W_lost</code> reports the power not given to the fluid; with <code>m_flow_small = 0</code>, or without <code>m_flow_nominal</code>, nothing is regularized and the pump cannot pass exactly zero flow without <code>V &gt; 0</code>. Set <code>V</code> to the pump's fluid volume when the flow can stop or reverse and that energy matters; the fluid then takes all the power and <code>W_lost</code> is 0.</p>
<p>With <code>use_powerCharacteristic = true</code> the efficiency <code>eta_is</code> is an output; it is reported as 0 where |<code>dh</code>| &le; <code>dh_small</code>.</p>
<p>Optional ports, all off by default: a heat port (<code>use_HeatPort</code>), a trace-substance port (<code>use_TraceMassPort</code>) and extra fluid ports at the fluid held in the pump (<code>use_FluidPorts</code>, which needs <code>V &gt; 0</code>). Without a volume the heat and trace substances go into the fluid leaving and are regularized below <code>m_flow_small</code>; <code>Q_lost</code> and <code>mC_lost</code> report what the flow does not carry. They are described in <code>BaseClasses.PartialPump_Simple</code>.</p>
<p>Quasidimensionless group (corrected, referred, or non-dimensional) definitions are summarised in Chart 4.2 of Source 1. Additional resource for corrected or referred speed: https://en.wikipedia.org/wiki/Corrected_speed.</p>
<p><br>Sources</p>
<p>1. P. P. WALSH and P. FLETCHER, <i>Gas Turbine Performance</i>, 2. ed., [repr.], Blackwell Science, Oxford (2004). </p>
</html>"));
end Pump_Controlled;
