within TRANSFORM.Fluid.Machines;
model Pump "Centrifugal pump model with a set point and a pressure state"
  extends TRANSFORM.Fluid.Machines.BaseClasses.PartialPump;
  parameter String controlType="RPM" "Quantity held at its set point" annotation (Dialog(group="Inputs Control Setting"), choices(
      choice="RPM",
      choice="m_flow",
      choice="pressure",
      choice="dp"));
  parameter Boolean use_port=false "= true to take the set point from inputSignal, false from an input"
    annotation (Dialog(group="Inputs Control Setting"));
  parameter Real k_inputSignal=1.0 "Factor on inputSignal"
    annotation (Dialog(group="Inputs Control Setting", enable=use_port));
  input Modelica.Units.NonSI.AngularVelocity_rpm N_input=N_nominal
    "Speed set point" annotation (Dialog(group="Inputs Control Setting",
        enable=if controlType == "RPM" and use_port == false then true
           else false));
  input SI.MassFlowRate m_flow_input=m_flow_nominal "Mass flow rate set point of one pump" annotation (Dialog(group="Inputs Control Setting",
        enable=if controlType == "m_flow" and use_port == false then true else false));
  input SI.Pressure p_input=if exposeState_b then p_b_start else p_a_start
    "Pressure set point at the port whose state the pump exposes" annotation (Dialog(group="Inputs Control Setting",
        enable=if controlType == "pressure" and use_port == false then true else false));
  input SI.PressureDifference dp_input=dp_nominal "Pressure rise set point" annotation (Dialog(group="Inputs Control Setting",
        enable=if controlType == "dp" and use_port == false then true else false));
  Modelica.Blocks.Interfaces.RealInput inputSignal  if use_port "Set point by controlType [rpm, kg/s per pump, or Pa]" annotation (Placement(transformation(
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
    elseif controlType == "pressure" then
      if exposeState_a and not exposeState_b then
        dp = port_b.p - inputSignal_int*k_inputSignal;
      elseif not exposeState_a and exposeState_b then
        dp = inputSignal_int*k_inputSignal - port_a.p;
      else
        assert(false,
          "Pressure control requires either exposeState_a or exposeState_b to be true but not both.");
      end if;
    elseif controlType == "dp" then
      dp = inputSignal_int*k_inputSignal;
    end if;
  else
    if controlType == "RPM" then
      N = max(N_input, 1e-3);
    elseif controlType == "m_flow" then
      m_flow = m_flow_input;
    elseif controlType == "pressure" then
      if exposeState_a and not exposeState_b then
        dp = port_b.p - p_input;
      elseif not exposeState_a and exposeState_b then
        dp = p_input - port_a.p;
      else
        assert(false,
          "Pressure control requires either exposeState_a or exposeState_b to be true but not both.");
      end if;
    elseif controlType == "dp" then
      dp = dp_input;
    end if;
  end if;
  annotation (defaultComponentName="pump", Documentation(info="<html>
<p>A centrifugal pump, or a group of <code>nParallel</code> identical pumps, run by one set point chosen with <code>controlType</code>: speed, mass flow rate, pressure or pressure rise. Its characteristics, volume and behavior at zero flow are described in <code>BaseClasses.PartialPump</code>; <code>Pump_wShaft</code> is the same pump driven by a mechanical shaft.</p>
<h4>Use</h4>
<ul>
<li>The pump is for normal running, see the page of <a href=\"modelica://TRANSFORM.Fluid.Machines\">Fluid.Machines</a>.</li>
<li>Set <code>d_nominal</code>: by default it is the density of the start values, so a new start value would change the pump.</li>
<li><code>controlType = \"pressure\"</code> sets the pressure at the port whose state the pump exposes: the outlet with <code>exposeState_b = true</code>, the inlet with <code>exposeState_a = true</code>.</li>
</ul>
</html>"), Icon(coordinateSystem(preserveAspectRatio=true, extent={{-100,-100},
            {100,100}})));
end Pump;
