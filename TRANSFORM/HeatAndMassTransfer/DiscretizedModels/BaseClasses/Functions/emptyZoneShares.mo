within TRANSFORM.HeatAndMassTransfer.DiscretizedModels.BaseClasses.Functions;
function emptyZoneShares "Shares of meanFactor, with an empty zone at the wall area where it lies"
  extends Modelica.Icons.Function;
  input Real fA[:,:] "fA[i,j] = part of variable[i] that lies in fixed[j], from Math.meanFactor";
  input SI.Area variable[size(fA, 1)] "Areas of the zones in order";
  input SI.Area fixed[size(fA, 2)] "Areas of the wall in order, same total as variable";
  output Real shares[size(fA, 1),size(fA, 2)] "fA, but 1 for the wall area at the border of an empty zone";
protected
  SI.Area total=sum(fixed) "Total area";
  SI.Area start "Area of the zones before zone i";
  SI.Area start_fixed "Area of the wall before wall area j";
  Integer jZone "Wall area on which zone i starts";
algorithm
  shares := fA;
  start := 0;
  for i in 1:size(fA, 1) loop
    if variable[i] <= 1e-9*total then
      jZone := 1;
      start_fixed := 0;
      for j in 1:size(fA, 2) loop
        if fixed[j] > 0 and start_fixed <= start then
          jZone := j;
        end if;
        start_fixed := start_fixed + fixed[j];
      end for;
      for j in 1:size(fA, 2) loop
        shares[i, j] := if j == jZone then 1 else 0;
      end for;
    end if;
    start := start + variable[i];
  end for;
  annotation (Documentation(info="<html>
<h4>Purpose</h4>
<p><code>Math.meanFactor</code> gives the shares of a zone in the areas of a wall, and zeros for a zone of size 0. With zeros, such a zone would have a temperature of 0 K and the heat given to it would be lost. This function gives it the wall area on which its border lies, so that its shares add up to 1 like those of the others.</p>
<h4>Arguments and result</h4>
<ul>
<li><code>fA[i,j]</code>, <code>variable[i]</code>, <code>fixed[j]</code>: the shares and the areas they were calculated from.</li>
<li><code>shares[i,j]</code>: the same as <code>fA</code> for each zone with more than 1e-9 of the total area.</li>
</ul>
<h4>Example</h4>
<p>Zones of 0.6, 0 and 0.4 m2 on two wall areas of 0.5 m2: the second zone starts at 0.6 m2, on the second wall area, and gets the shares 0 and 1.</p>
</html>"));
end emptyZoneShares;
