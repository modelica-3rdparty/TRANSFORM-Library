within TRANSFORM.HeatExchangers.Utilities.Functions;
function UA
  "Overall conductance of thermal resistances in series and parallel"
  extends Modelica.Icons.Function;
  input Integer n "# of sections";
  input Boolean[n] isSeries "= true for each section in series, false in parallel";
  input SI.ThermalResistance[n,:] R "Thermal resistances, one row per section";
  output SI.ThermalConductance UA "Overall heat transfer conductance";
  output SI.ThermalResistance R_total "Total thermal resistance";
protected
  Integer[:] Rsize = size(R);
  Integer nRow = Rsize[1] "# of sections";
  Integer nColumn = Rsize[2] "# of resistances per section";
  SI.ThermalResistance[n] Rsums "Resistance of each section";
  SI.ThermalResistance modR "Modified R to account for zeros in parallel resistances";
algorithm
  R_total :=0;
  assert(n==size(isSeries,1), "The number of values in isSeries must be equal to the number of sections of thermal resistances 'n'");
  assert(n==nRow, "The number of rows in R must be equal to the number of sections of thermal resistances 'n'");
  for i in 1:nRow loop
    if isSeries[i] then
      Rsums[i] := sum(R[i, :]);
    else
      modR :=0;
      for j in 1:nColumn loop
        if R[i,j] <> 0 then
          modR :=modR + 1/R[i, j];
        else
          modR :=modR;
        end if;
      end for;
      Rsums[i] := 1/modR;
    end if;
  end for;
  R_total :=sum(Rsums);
  UA :=1/R_total;
  annotation (Documentation(info="<html>
<p>Overall conductance of a chain of sections, each a set of thermal resistances in series or in parallel. The sections themselves are in series.</p>
<ul>
<li>Give one row of <code>R</code> per section and fill shorter rows with zeros. In a parallel section a zero is skipped, so it stands for no path, not for a path without resistance.</li>
</ul>
</html>"));
end UA;
