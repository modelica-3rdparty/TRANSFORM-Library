within TRANSFORM.Utilities.ErrorAnalysis;
block UnitTests
  "Variables tracked by a regression test and their errors"
  parameter Integer n=1 "# of variables in x and x_reference";
  input Real x[n] "Variables tracked by the regression test"
    annotation (Dialog(group="Inputs"));
  input Real x_reference[n]=fill(0, n) "Reference values"
    annotation (Dialog(group="Inputs"));
  parameter Boolean errorCalcs=false
    "= true to calculate the errors of x against x_reference"
    annotation (Dialog(group="Parameters: Error Calculation"), Evaluate=true);
  parameter Real errorExpected=1e-6
    "Error_rms below which the test passes" annotation (Dialog(group="Parameters: Error Calculation",
        enable=errorCalcs));
  parameter SI.Time t_check=-Modelica.Constants.inf
    "Time from which Error_rms counts for allPassed, by default the whole run" annotation (Dialog(
        group="Parameters: Error Calculation", enable=errorCalcs));
  parameter Real tolerance=100*Modelica.Constants.eps
    "Magnitude up to which a value counts as zero" annotation (Dialog(
        group="Parameters: Error Calculation", enable=errorCalcs));
  parameter Boolean printResult=false "= true to write the result to unitTest_results.txt"
    annotation (Dialog(group="Parameters: Error Calculation", enable=errorCalcs),
      Evaluate=true);
  parameter String name="" "Name written after the result"
    annotation (Dialog(group="Parameters: Error Calculation", enable=
          printResult and errorCalcs));
  Real Error_rms "Root mean square of the absolute errors";
  Real Error_rmsRel "Root mean square of the relative errors";
  Real[n] Error_abs "Absolute error (x - x_reference)";
  SItf.NonDim[n] Error_rel "Relative error (x - x_reference)/x_reference";
  Boolean allPassed(start=true)
    "= false once Error_rms is not below errorExpected at a time from t_check on";
protected
  Real passedTest(start=0) "1 if Error_rms < errorExpected, 0 if not, 2 if not checked";
equation
  if errorCalcs then
    (Error_rms,Error_rmsRel,Error_abs,Error_rel,passedTest) =
      TRANSFORM.Utilities.ErrorAnalysis.AbsRelRMS(
      x,
      x_reference,
      errorExpected,
      tolerance);
  else
    Error_rms = Modelica.Constants.inf;
    Error_rmsRel = Modelica.Constants.inf;
    Error_abs = fill(Modelica.Constants.inf, n);
    Error_rel = fill(Modelica.Constants.inf, n);
    passedTest = 2;
  end if;
  // initial() also catches an error that is there from the start and never changes
  when {initial(), errorCalcs and passedTest < 1 and time >= t_check} then
    allPassed = not (errorCalcs and passedTest < 1 and time >= t_check);
  end when;
  if printResult then
    when terminal() then
      Modelica.Utilities.Streams.print(String(allPassed) + " | " + name, "unitTest_results.txt");
    end when;
  end if;
          // fillColor=DynamicSelect({255,255,255}, if not errorCals then {222,222,0} else (if allPassed
          //      then {0,191,0} else {255,61,44})),
  annotation (
    defaultComponentName="unitTests",
    Icon(coordinateSystem(preserveAspectRatio=false), graphics={
        Ellipse(
          extent={{-100,100},{100,-100}},
          lineColor={0,0,0},
          fillColor=DynamicSelect({255,255,255}, if not errorCalcs then {222,222,0} else (if allPassed
               then {0,191,0} else {255,61,44})),
          fillPattern=FillPattern.Solid),
        Rectangle(
          extent={{-51,-40},{-48,60}},
          fillColor={0,0,0},
          fillPattern=FillPattern.Solid,
          pattern=LinePattern.None,
          lineColor={0,0,0}),
        Rectangle(
          extent={{-1,-49.5},{1,49.5}},
          fillColor={0,0,0},
          fillPattern=FillPattern.Solid,
          origin={0.5,-39},
          rotation=-90,
          pattern=LinePattern.None,
          lineColor={0,0,0}),
        Ellipse(
          extent={{-33,-6},{-29,-10}},
          fillColor={255,0,0},
          fillPattern=FillPattern.Solid,
          pattern=LinePattern.None),
        Rectangle(
          extent={{-33,-12},{-29,-16}},
          pattern=LinePattern.None,
          fillColor={0,0,255},
          fillPattern=FillPattern.Solid,
          lineColor={0,0,0}),
        Ellipse(
          extent={{-21,10},{-17,6}},
          fillColor={255,0,0},
          fillPattern=FillPattern.Solid,
          pattern=LinePattern.None),
        Ellipse(
          extent={{1,12},{5,8}},
          fillColor={255,0,0},
          fillPattern=FillPattern.Solid,
          pattern=LinePattern.None),
        Ellipse(
          extent={{21,20},{25,16}},
          fillColor={255,0,0},
          fillPattern=FillPattern.Solid,
          pattern=LinePattern.None),
        Rectangle(
          extent={{-21,4},{-17,0}},
          pattern=LinePattern.None,
          fillColor={0,0,255},
          fillPattern=FillPattern.Solid,
          lineColor={0,0,0}),
        Rectangle(
          extent={{1,8},{5,4}},
          pattern=LinePattern.None,
          fillColor={0,0,255},
          fillPattern=FillPattern.Solid,
          lineColor={0,0,0}),
        Rectangle(
          extent={{23,18},{27,14}},
          pattern=LinePattern.None,
          fillColor={0,0,255},
          fillPattern=FillPattern.Solid,
          lineColor={0,0,0}),
        Line(
          points={{-48,-38},{-30,-24},{-18,-32},{4,-36},{26,-38}},
          color={0,0,0},
          smooth=Smooth.Bezier),
        Text(
          extent={{-102,136},{102,110}},
          textColor={0,0,0},
          textString="%name")}),
    Diagram(coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Holds the variables <code>x</code> that a regression test of the model tracks, and can compare them with reference values.</p>
<ul>
<li>Nothing is compared unless <code>errorCalcs = true</code>; until then all errors are infinite. The errors are those of <a href=\"modelica://TRANSFORM.Utilities.ErrorAnalysis.AbsRelRMS\">AbsRelRMS</a>, with <code>x_reference</code> as the reference.</li>
<li><code>allPassed</code> judges the whole run from <code>t_check</code> on, the first moment included: once false, it stays false.</li>
</ul>
</html>"));
end UnitTests;
