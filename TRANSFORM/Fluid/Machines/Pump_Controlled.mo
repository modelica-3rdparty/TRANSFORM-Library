within TRANSFORM.Fluid.Machines;
model Pump_Controlled "Centrifugal pump model with a set point"
  extends BaseClasses.PartialPump_nom;

  parameter String controlType="RPM" "Quantity held at its set point" annotation (Dialog(group="Inputs Control Setting"),
      choices(
      choice="RPM",
      choice="m_flow",
      choice="pressure_a",
      choice="pressure_b",
      choice="dp"));

  parameter Boolean use_port=false "= true to take the set point from inputSignal, false from an input"
    annotation (Dialog(group="Inputs Control Setting"));
  parameter Real k_inputSignal=1.0 "Factor on inputSignal"
    annotation (Dialog(group="Inputs Control Setting", enable=use_port));
  input Modelica.Units.NonSI.AngularVelocity_rpm N_input=N_nominal
    "Speed set point" annotation (Dialog(group="Inputs Control Setting",
        enable=if controlType == "RPM" and use_port == false then true else false));
  input SI.MassFlowRate m_flow_input=m_flow_nominal
    "Mass flow rate set point of one pump" annotation (Dialog(group="Inputs Control Setting",
        enable=if controlType == "m_flow" and use_port == false then true else false));
  input SI.Pressure p_input=if controlType == "pressure_a" then p_a_start else p_b_start
    "Pressure set point at port_a (pressure_a) or port_b (pressure_b)" annotation (Dialog(group="Inputs Control Setting",
        enable=(controlType == "pressure_a" or controlType == "pressure_b") and use_port == false));
  input SI.PressureDifference dp_input=dp_nominal "Pressure rise set point"
    annotation (Dialog(group="Inputs Control Setting", enable=if controlType == "dp"
           and use_port == false then true else false));

  Modelica.Blocks.Interfaces.RealInput inputSignal if use_port "Set point by controlType [rpm, kg/s per pump, or Pa]" annotation (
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
<p>A centrifugal pump, or a group of <code>nParallel</code> identical pumps, run by one set point chosen with <code>controlType</code>: speed, mass flow rate, pressure at either port, or pressure rise. <code>Pump_Mechanical</code> is the same pump driven by a shaft. The nominal values, the volume, the optional ports and the behavior at zero flow are described in <code>BaseClasses.PartialPump_Simple</code>.</p>
<h4>Use</h4>
<ul>
<li>The pump is for normal running, see the page of <a href=\"modelica://TRANSFORM.Fluid.Machines\">Fluid.Machines</a>.</li>
<li>Set <code>dp_nominal</code>, <code>m_flow_nominal</code> and <code>d_nominal</code>: by default they follow the start values, so a new start value would change the pump.</li>
<li>Each characteristic describes one pump at <code>N_nominal</code> and <code>diameter_nominal</code>; the affinity laws scale it to other speeds and impeller diameters (the two choices of <code>impellerScaling</code> are described in <code>BaseClasses.PartialPump</code>).</li>
<li>With <code>use_powerCharacteristic = true</code>, choose a <code>PowerChar</code> too: the default draws no power.</li>
<li>When the flow can stop or reverse, use a power characteristic, or an efficiency that stays above zero: by default the quadratic efficiency curves give zero at zero flow, which stops the run.</li>
</ul>
</html>"));
end Pump_Controlled;
