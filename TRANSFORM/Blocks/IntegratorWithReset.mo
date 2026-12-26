within TRANSFORM.Blocks;
block IntegratorWithReset "Integrator whose output can be reset"
  extends Modelica.Blocks.Interfaces.SISO(y(start=y_start));
  parameter Real k(unit="1")=1 "Integrator gain";
  /* InitialState is the default, because it was the default in Modelica 2.2
     and therefore this setting is backward compatible
  */
  parameter Modelica.Blocks.Types.Init initType=Modelica.Blocks.Types.Init.InitialState
    "Type of initialization (1: no init, 2: steady state, 3,4: initial output)"
    annotation(Evaluate=true,
      Dialog(group="Initialization"));
  parameter Real y_start=0 "Start or guess value of the output (= state)"
    annotation (Dialog(group="Initialization"));
  parameter TRANSFORM.Types.Reset reset = TRANSFORM.Types.Reset.Disabled
    "Choice of the value after a reset, or no reset";
  parameter Real y_reset = 0
    "Output after a reset with reset = Parameter"
    annotation(Evaluate=true,
               Dialog(
                 enable=reset == TRANSFORM.Types.Reset.Parameter,
                 group="Integrator reset"));
  Modelica.Blocks.Interfaces.RealInput y_reset_in
    if reset == TRANSFORM.Types.Reset.Input
    "Output after a reset with reset = Input"
    annotation (Placement(transformation(extent={{-140,-100},{-100,-60}})));
  Modelica.Blocks.Interfaces.BooleanInput trigger
    if reset <> TRANSFORM.Types.Reset.Disabled
    "Resets the output when it becomes true"
    annotation (Placement(transformation(extent={{-20,-20},{20,20}}, rotation=90,
        origin={0,-120}), iconTransformation(
        extent={{-20,-20},{20,20}},
        rotation=90,
        origin={0,-120})));
protected
  Modelica.Blocks.Interfaces.RealInput y_reset_internal
   "Internal connector for integrator reset";
  Modelica.Blocks.Interfaces.BooleanInput trigger_internal
    "Needed to use conditional connector trigger";
initial equation
  if initType == Modelica.Blocks.Types.Init.SteadyState then
     der(y) = 0;
  elseif initType == Modelica.Blocks.Types.Init.InitialState or
         initType == Modelica.Blocks.Types.Init.InitialOutput then
    y = y_start;
  end if;
equation
  der(y) = k*u;
  // Equations for integrator reset
  connect(trigger, trigger_internal);
  connect(y_reset_in, y_reset_internal);
  if reset <> TRANSFORM.Types.Reset.Input then
    y_reset_internal = y_reset;
  end if;
  if reset == TRANSFORM.Types.Reset.Disabled then
    trigger_internal = false;
  else
    when trigger_internal then
      reinit(y, y_reset_internal);
    end when;
  end if;
  annotation (
defaultComponentName="intWitRes",
    Documentation(info="<html>
<p>Integral of <code>k*u</code>, as in <a href=\"modelica://Modelica.Blocks.Continuous.Integrator\">Modelica.Blocks.Continuous.Integrator</a>, with a reset of the output to a parameter or to an input signal. The reset acts at the instant <code>trigger</code> becomes true; while <code>trigger</code> stays true the integration goes on. A <code>trigger</code> that is true from the start does not reset it.</p>
<p>Equations, use, example and checks: <a href=\"https://wyrdlab.github.io/TRANSFORM-Library/Blocks/IntegratorWithReset.html\">Signals and smooth steps</a> (web page).</p>
</html>", revisions="<html>
<p>Modified from IBPSA Library</p>
</html>"),
Icon(coordinateSystem(
          preserveAspectRatio=true,
          extent={{-100.0,-100.0},{100.0,100.0}}),
        graphics={
        Bitmap(extent={{-62,-76},{72,88}}, fileName=
              "modelica://TRANSFORM/Resources/Images/Icons/Integral.jpg"),
          Text(
            extent={{-88,-94},{212,-54}},
          textColor={0,0,0},
          textString="y_reset_in",
          visible=reset == TRANSFORM.Types.Reset.Input,
          horizontalAlignment=TextAlignment.Left),
          Text(
            extent={{-88,56},{206,92}},
          textColor={0,0,0},
          textString="k=%k",
          horizontalAlignment=TextAlignment.Left),
          Text(
            extent={{-92,-12},{208,28}},
          textColor={0,0,0},
          horizontalAlignment=TextAlignment.Left,
          textString="u"),
          Text(
            extent={{70,-14},{370,26}},
          textColor={0,0,0},
          horizontalAlignment=TextAlignment.Left,
          textString="y")}));
end IntegratorWithReset;
