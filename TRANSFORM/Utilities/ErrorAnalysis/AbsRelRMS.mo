within TRANSFORM.Utilities.ErrorAnalysis;
function AbsRelRMS
  "Absolute, relative and root mean square errors"
  extends Icons.Function;
input Real[:] x_1 "Values of interest" annotation(Dialog(group="Inputs"));
input Real[:] x_2 "Reference values" annotation(Dialog(group="Inputs"));
input Real errorExpected = 1e-6 "Error_rms below which the test passes";
input Real tolerance = 100*Modelica.Constants.eps "Magnitude up to which a value counts as zero";
output Real Error_rms "Root mean square of the absolute errors";
output Real Error_rmsRel "Root mean square of the relative errors";
output Real[size(x_1,1)] Error_abs "Absolute error (x_1 - x_2)";
output SItf.NonDim[size(x_1,1)] Error_rel "Relative error (x_1 - x_2)/x_2";
output Real passedTest "1 if Error_rms < errorExpected, otherwise 0";
protected
  Integer n=size(x_1,1) "# of values";
  Real[n] Error_absRaw "Absolute error not filtered by machine tolerance";
  SItf.NonDim[n] Error_relRaw "Relative error not filtered by machine tolerance";
algorithm
  for i in 1:n loop
    Error_absRaw[i] :=x_1[i] - x_2[i];
    Error_abs[i] :=noEvent(if abs(Error_absRaw[i]) <= tolerance then 0 else
      Error_absRaw[i]);
    if abs(x_2[i]) <= tolerance then
      Error_relRaw[i] :=x_1[i];
    else
      Error_relRaw[i] :=Error_absRaw[i]/x_2[i];
    end if;
      Error_rel[i] :=noEvent(if abs(Error_relRaw[i]) <= tolerance then 0 else
      Error_relRaw[i]);
  end for;
  Error_rms :=sqrt(sum(Error_abs .^ 2)/n);
  Error_rmsRel :=sqrt(sum(Error_rel .^ 2)/n);
  passedTest:=if Error_rms < errorExpected then 1 else 0;
  annotation (defaultComponentName="summary_Error",
  Icon(coordinateSystem(preserveAspectRatio=false), graphics={
        Text(
          extent={{-102,136},{102,110}},
          textColor={0,0,0},
          textString="%name")}),                     Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Differences between <code>x_1</code> and the reference values <code>x_2</code>, element by element and as root mean square values.</p>
<ul>
<li>Where <code>abs(x_2[i]) &lt;= tolerance</code>, the relative error is simply <code>x_1[i]</code>.</li>
<li><code>passedTest</code> uses the absolute errors, so elements with large numbers, such as a pressure in Pa, decide the result.</li>
</ul>
</html>"));
end AbsRelRMS;
