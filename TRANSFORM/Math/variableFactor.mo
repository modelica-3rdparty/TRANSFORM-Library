within TRANSFORM.Math;
function variableFactor
  "Share of each fixed area that lies in each variable area"
  extends TRANSFORM.Icons.Function;
  input Real[:] variable "Variable areas in order, same total as fixed";
  input Real[:] fixed "Fixed areas in order, same total as variable";
  output Real[size(variable,1), size(fixed,1)] f "f[i,j] = part of fixed[j] that lies in variable[i], 0 to 1";
protected
  Real total_variable=sum(variable) "Sum of the variable areas";
  Real total_fixed=sum(fixed) "Sum of the fixed areas";
  Real scale "Factor that gives both the same total";
  Real var_a "Start of variable area i";
  Real var_b "End of variable area i";
  Real fix_a "Start of fixed area j";
  Real fix_b "End of fixed area j";
algorithm
  assert(abs(total_variable - total_fixed) <= 1e-6*max(abs(total_variable), abs(total_fixed)),
    "The variable and the fixed areas must have the same total, but it is " + String(total_variable, significantDigits=10) + " and " + String(total_fixed, significantDigits=10));
  scale := if total_variable > 0 then total_fixed/total_variable else 1;
  var_b := 0;
  for i in 1:size(variable,1) loop
    var_a := var_b;
    var_b := var_a + scale*variable[i];
    fix_b := 0;
    for j in 1:size(fixed,1) loop
      fix_a := fix_b;
      fix_b := fix_a + fixed[j];
      if min(var_b, fix_b) > max(var_a, fix_a) then
        f[i,j] := (min(var_b, fix_b) - max(var_a, fix_a))/fixed[j];
      else
        f[i,j] := 0;
      end if;
    end for;
  end for;
  annotation (Documentation(info="<html>
<p>Compares two divisions of the same area, for example the two fluid zones of a vessel, whose areas change with the level, and the nodes of its wall, whose areas are fixed. Both start at the same end and must have the same total, or the function stops with a message; a relative difference up to 1e-6, as from rounding, is spread over the variable areas. <code>f[i,j]</code> is the overlap of <code>variable[i]</code> and <code>fixed[j]</code>, divided by <code>fixed[j]</code>, so each column adds up to 1 and the heat of the fixed areas is shared out completely:</p>
<p><code>Q_flows_variable[i] = -f[i,:]*Q_flows_fixed</code>, for a heat flux that is uniform over each fixed area.</p>
<p><a href=\"modelica://TRANSFORM.Math.meanFactor\">meanFactor</a> gives the shares of the variable areas, for the mean temperature of each.</p>
</html>"));
end variableFactor;
