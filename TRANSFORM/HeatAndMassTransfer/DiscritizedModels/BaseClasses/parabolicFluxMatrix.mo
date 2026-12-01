within TRANSFORM.HeatAndMassTransfer.DiscritizedModels.BaseClasses;
function parabolicFluxMatrix "Matrix G of a line of volumes: the flow rates are G*(conductivity*temperature difference) over its steps"
  extends Modelica.Icons.Function;
  input SI.Area faceAreas[:] "Area of each volume face";
  input SI.Volume Vs[size(faceAreas, 1) - 1] "Volumes";
  input SI.Length dlengths[size(faceAreas, 1) - 1] "Length of each volume";
  input Integer nFM "# of flow models";
  input Boolean exposeState_a "= true if the state of volume [1] is at face 1";
  input Boolean exposeState_b "= true if the state of volume [end] is at face [end]";
  input Boolean isClosed "= true if the line is closed on itself";
  output Real G[nFM,nFM](each unit="m") "Conductance per conductivity";
protected
  Integer n=size(Vs, 1);
  Integer iF=if exposeState_a then 1 else 0 "Face of step k is F = k + iF";
  Real vf[size(Vs, 1) + 1] "Volume below each face";
  Real J[size(Vs, 1),4] "Moments of each volume";
  Real M[nFM,nFM];
  Real w[3];
  Integer F;
  Integer p "First of the faces whose flow rates are used";
  Integer last "Last of them";
  Integer iL;
  Integer iR;
  Integer f;
  Integer r;
  Real tmp;
algorithm
  vf[1] := 0;
  for i in 1:n loop
    vf[i + 1] := vf[i] + Vs[i];
    (J[i, 1],J[i, 2],J[i, 3],J[i, 4]) := fluxMoments(faceAreas[i], faceAreas[i + 1], Vs[i], dlengths[i]);
  end for;
  M := zeros(nFM, nFM);
  for k in 1:nFM loop
    F := k + iF;
    // Volumes before and after the face, and the faces whose flow rates are used; a face with an exposed state has none
    iL := if F >= 2 then F - 1 else n;
    iR := if F <= n then F else 1;
    p := if F == 1 then 1 elseif F == n + 1 then max(if exposeState_a then 2 else 1, n - 1) else max(2, min(F - 1, n - 2));
    last := min(p + 2, if F == n + 1 or (F == 1 and not exposeState_b) then n + 1 else n);
    (w[1],w[2],w[3]) := parabolicFluxWeights(
      vf,
      F,
      p,
      last,
      F >= 2 or isClosed,
      iL == 1 and exposeState_a and not isClosed,
      Vs[iL],
      J[iL, :],
      F <= n or isClosed,
      iR == n and exposeState_b and not isClosed,
      Vs[iR],
      J[iR, :],
      isClosed,
      faceAreas[1] <= 0,
      faceAreas[n + 1] <= 0);
    for j in 1:3 loop
      if isClosed then
        f := F + j - 2;
        // Faces 1 and n + 1 of a closed line are the same
        f := if f < 1 then n elseif f > n + 1 then 2 else f;
        f := if iF == 1 and f == 1 then n + 1 elseif iF == 0 and f == n + 1 then 1 else f;
        M[k, f - iF] := M[k, f - iF] + w[j];
      elseif p + j - 1 <= last then
        M[k, p + j - 1 - iF] := M[k, p + j - 1 - iF] + w[j];
      end if;
    end for;
  end for;
  // Inverse of M by Gauss-Jordan elimination with row exchange
  G := identity(nFM);
  for c in 1:nFM loop
    r := c;
    for k in c + 1:nFM loop
      if abs(M[k, c]) > abs(M[r, c]) then
        r := k;
      end if;
    end for;
    if r <> c then
      for j in 1:nFM loop
        tmp := M[c, j];
        M[c, j] := M[r, j];
        M[r, j] := tmp;
        tmp := G[c, j];
        G[c, j] := G[r, j];
        G[r, j] := tmp;
      end for;
    end if;
    tmp := M[c, c];
    for j in 1:nFM loop
      M[c, j] := M[c, j]/tmp;
      G[c, j] := G[c, j]/tmp;
    end for;
    for k in 1:nFM loop
      if k <> c then
        tmp := M[k, c];
        if tmp <> 0 then
          for j in 1:nFM loop
            M[k, j] := M[k, j] - tmp*M[c, j];
            G[k, j] := G[k, j] - tmp*G[c, j];
          end for;
        end if;
      end if;
    end for;
  end for;
  annotation (Inline=false, Documentation(info="<html>
<p>The flow rates along a line are solved together, inside this function, so that a tool has no equation system to solve. The matrix depends on the geometry only.</p>
</html>"));
end parabolicFluxMatrix;
