%% UAV mass budget
% Click Run. Enter accepts each suggested mass in grams and leaves an
% optional uncertainty unknown. The chart updates with each run.
itemNames = {'Nozzle'; 'Chamber'; 'Solid fuel'};
suggestedMass_g = [1087; 701; 396];
enteredMass_g = zeros(size(suggestedMass_g));
for k = 1:numel(itemNames)
    prompt = sprintf('%s mass in g [%g]: ', itemNames{k}, suggestedMass_g(k));
    enteredMass_g(k) = readValue(prompt, suggestedMass_g(k), false);
end
enteredSubtotal_g = sum(enteredMass_g);
fprintf('\nThree entered items: %g g (%.3f kg).\n', enteredSubtotal_g, enteredSubtotal_g/1000);

% Uncertainties are bounds per item. Enter 10 for +/-10 g, 5% for +/-5%,
% or leave blank if unknown. Only a stated zero means zero uncertainty.
enteredParts = cell(numel(itemNames), 6);
for k = 1:numel(itemNames)
    prompt = sprintf('%s uncertainty (g or %%, Enter if unknown): ', itemNames{k});
    [tol, unit] = readValue(prompt, NaN, true);
    enteredParts(k,:) = {itemNames{k}, 1, enteredMass_g(k), tol, unit, 'User input'};
end

%% Remaining team inputs (edit this section as information arrives)
% Columns: item, quantity carried, grams per unit, tolerance per unit, 'g' or '%', source.
% Record the scale reading, datasheet or owner's estimate used for the mass and tolerance.
% Example syntax for one harness: 'Harness and connectors', 1, 500, 100, 'g', 'Owner estimate'
% Unknown = NaN. For absent or already counted items, use quantity 0 and note the reason.
% E. Clivio, APA-SYS-PT-001 Product Tree, draft Rev. 0.4 (30 Nov 2026),
% pp. 3-6. Scope is installed aircraft hardware. Exclude ground equipment.
% https://drive.google.com/drive/folders/1XVQeTjyk8TtUtMgsIZV75oE7EsKQPsct
% One set means the whole row is weighed once. Empty tolerances stay unknown.
pt = 'APA-SYS-PT-001 rev 0.4';
% TODO (IRIS) - BURASI DOLDURULACAK / Complete after the controller scheme arrives.
% On each marked row, the first NaN is unit mass (g), the second is tolerance.
% Use the scheme to identify what is fitted. If it gives no mass or tolerance,
% keep NaN until a measurement or datasheet is available. Append its reference
% to the source column. If another weighed board includes the item, set qty to
% 0 and name that board in the source. Add a row for any extra separate board.
otherParts = {
    'FC-01 receiver, bare',                1,   1.4, NaN, 'g', [pt ' pp.3,6; R-07; excludes antennas']
    'FC-01 antenna set',                   1,   NaN, NaN, 'g', [pt ' p.3; weight excluded from bare receiver']
    'FC-02 flight control unit',           1,   NaN, NaN, 'g', [pt ' p.3; controller scheme pending (Iris)']  % TODO (IRIS): record the selected board and mass including any carrier.
    'FC-03 to FC-05 servos, full set',     1,   132, NaN, 'g', [pt ' pp.3,6; R-07; five servos together; C-02']
    'FC-03.2 aileron linkages',            2,   NaN, NaN, 'g', [pt ' p.3']
    'FC-04.2 elevator linkages',           2,   NaN, NaN, 'g', [pt ' p.3']
    'FC-05.2 rudder linkage',              1,   NaN, NaN, 'g', [pt ' p.3']
    'FC-06 wiring harness',                1,   NaN, NaN, 'g', [pt ' p.3; device-supplied cables counted with device']  % TODO (IRIS): confirm which cables are separate; enter the mass of that harness only.
    'AV-01.1 inertial unit',               1,   NaN, NaN, 'g', [pt ' p.3; check integration with Iris']  % TODO (IRIS): mark as included in its board, or enter the separate unit mass.
    'AV-01.2 GNSS receiver',               1,   NaN, NaN, 'g', [pt ' p.3; check integration with Iris']  % TODO (IRIS): identify the receiver and record its separate or included mass.
    'AV-01.3 air data sensor',             1,   NaN, NaN, 'g', [pt ' p.3; check integration with Iris']  % TODO (IRIS): confirm the installed device and whether its mass is already included.
    'AV-01.4 instrumentation set',         1,   NaN, NaN, 'g', [pt ' p.3; one group; individual sensors pending']  % TODO (IRIS): confirm the installed items and record their combined separate mass.
    'AV-02 data logger',                   1,   NaN, NaN, 'g', [pt ' p.3; check integration with Iris']  % TODO (IRIS): confirm whether logging is on the controller or a separate weighed unit.
    'EP-01 battery packs',                 2,   NaN, NaN, 'g', [pt ' pp.4,6; installed pack masses unknown']
    'EP-02 speed controller',              1,   NaN, NaN, 'g', [pt ' p.4; variant pending']
    'EP-03 electric motor',                1,   NaN, NaN, 'g', [pt ' pp.4,6; v6 point mass only; variant pending']
    'EP-04.1 propeller blades, pair',      1,    19,   1, 'g', [pt ' pp.4,6; R-07; midpoint of 18-20 g per pair']
    'EP-04.2 spinner and hub',             1,    17, NaN, 'g', [pt ' pp.4,6; R-07; one assembly']
    'RP remaining onboard hardware, set',   1,   NaN, NaN, 'g', [pt ' pp.4,7; exclude the three interactive entries']
};
% If a board includes a listed sensor/logger, set its separate quantity to 0
% and record the covering board in the source. Confirm using Iris's scheme.
% Section 6 lists 7.290 kg for v6. It includes an unallocated 0.500 kg Box
% and model-only values, while 22 of 35 airborne leaf items are absent.
% The 0.200 kg battery point and 0.175 kg motor point are model references.
% The three interactive entries use the user's current values; do not add v6
% values for the same items. Keep the airframe under ONE structural share.
% Confirm coverage of AF-01 to AF-05 including mounts and airborne landing
% equipment with Structures. Ground launch equipment is outside this budget.
% Example format: [20 25 30] percent of COMPLETE takeoff mass.
structurePct = [NaN NaN NaN];   % [lower nominal upper] in percent
structureSource = '';           % who supplied the share or what it was based on

%% Calculation and figure
% Result vectors are in grams in this order: [lower nominal upper].
parts = [enteredParts; otherParts];
uavBudget = massBudget(parts, structurePct, structureSource);
showBudget(uavBudget);
% To save the current figure, run: exportgraphics(gcf,'uav_mass_budget.png','Resolution',200)

function [value, unit] = readValue(prompt, defaultValue, allowPercent)
    while true
        raw = strtrim(input(prompt, 's'));
        unit = 'g';
        if isempty(raw)
            value = defaultValue;
            return
        end
        if allowPercent && endsWith(raw,'%')
            unit = '%';
            raw = raw(1:end-1);
        elseif endsWith(lower(raw),'g')
            raw = raw(1:end-1);
        end
        value = str2double(strrep(strtrim(raw), ',', '.'));
        if isreal(value) && isfinite(value) && value >= 0
            return
        end
        fprintf('Enter a nonnegative number, without a thousands separator.\n');
    end
end

function b = massBudget(parts, sPct, sSource)
    qty = cell2mat(parts(:,2));
    unit_g = cell2mat(parts(:,3));
    tol = cell2mat(parts(:,4));
    knownQty = qty(~isnan(qty));
    if any(isinf([qty; unit_g; tol])) || any(knownQty < 0 | knownQty ~= fix(knownQty)) ...
            || any(unit_g < 0 | tol < 0) || any(~ismember(parts(:,5), {'g','%'}))
        error('Check quantities, gram values and tolerance units. Use NaN for unknown numbers.');
    end
    validateattributes(sPct, {'numeric'}, {'real','size',[1 3]});
    given = sPct(~isnan(sPct));
    if any(given < 0 | given >= 100) || any(diff(given) < 0)
        error('Structural shares must be ordered: 0 <= lower <= nominal <= upper < 100.');
    end

    isPct = strcmp(parts(:,5), '%');
    tol(isPct) = unit_g(isPct) .* tol(isPct) / 100;
    known = qty > 0 & isfinite(unit_g);
    nom = qty(known) .* unit_g(known);
    delta = qty(known) .* tol(known);
    low = nom - delta;
    low(low < 0) = 0;   % A physical mass range stops at zero. NaN stays unknown.
    b.names = parts(known,1);
    b.items_g = [low, nom, nom + delta];
    b.subtotal_g = sum(b.items_g, 1);   % An unknown bound propagates to the subtotal.
    b.total_g = NaN(1,3);
    b.structure_g = NaN(1,3);

    sources = strtrim(string(parts(:,6)));
    pending = isnan(qty) | (qty > 0 & isnan(unit_g)) | ismissing(sources) | strlength(sources) == 0;
    f = sPct / 100;
    sSource = strtrim(string(sSource));
    hasStructure = isfinite(f(2)) && ~ismissing(sSource) && strlength(sSource) > 0;
    if ~any(pending) && hasStructure && any(known)
        % For each bound: total mass = parts subtotal + f * total mass.
        b.total_g = b.subtotal_g ./ (1-f);
        b.structure_g = b.total_g .* f;
        % A fixed share of zero implies zero structural mass even if other bounds are unknown.
        b.structure_g(f == 0) = 0;
    end

    if any(pending)
        fprintf('Missing mass, quantity or source: %s.\n', strjoin(parts(pending,1), ', '));
    end
    if any(known & isnan(tol))
        fprintf('Pending item uncertainties: %s.\n', strjoin(parts(known & isnan(tol),1), ', '));
    end
    if ~hasStructure || any(isnan(f))
        fprintf('Structural share pending: check the lower, nominal and upper percentages and source.\n');
    end
end

function showBudget(b)
    if isnan(b.total_g(2))
        label = 'Known items subtotal';
        summary = b.subtotal_g;
        status = 'Aircraft total pending';
    else
        label = 'Total takeoff mass';
        summary = b.total_g;
        status = 'All installed masses accounted for';
    end
    if all(isfinite(summary))
        detail = sprintf('%.3f to %.3f kg', summary(1)/1000, summary(3)/1000);
    else
        detail = 'uncertainty pending';
    end
    header = sprintf('%s  |  %.3f kg', label, summary(2)/1000);
    fprintf('%s (%s). %s.\n', header, detail, status);

    names = [{label}; b.names];
    values = [summary; b.items_g];
    if isfinite(b.structure_g(2))
        names{end+1,1} = 'Airframe structures';
        values(end+1,:) = b.structure_g;
    end
    fig = figure('Name','UAV mass budget','NumberTitle','off','Color','w', ...
        'Position',[120 120 880 max(380, 165+36*numel(names))]);
    ax = axes('Parent',fig);
    hold(ax,'on');
    y = (1:numel(names)).';
    bounded = all(isfinite(values),2);
    teal = [0.00 0.43 0.48];
    ink = [0.12 0.23 0.32];
    if any(bounded)
        a = values(bounded,:);
        errorbar(ax, a(:,2), y(bounded), a(:,2)-a(:,1), a(:,3)-a(:,2), 'horizontal', ...
            'Marker','o','MarkerFaceColor',teal,'Color',teal,'LineStyle','none','LineWidth',1.6,'CapSize',10);
    end
    if any(~bounded)
        plot(ax, values(~bounded,2), y(~bounded), 'o', 'LineStyle','none', ...
            'Color',ink,'MarkerSize',8,'LineWidth',1.7,'MarkerFaceColor','w');
    end
    xmax = max([1; values(isfinite(values))]);
    xlim(ax,[0 1.12*xmax]);
    set(ax,'YDir','reverse','YTick',y,'YTickLabel',names,'YLim',[0.5 numel(y)+0.5], ...
        'TickLabelInterpreter','none','XGrid','on','Box','off','Color','w','XColor',ink,'YColor',ink);
    title(ax, {header, [status '  |  ' detail]}, 'Color',ink);
    xlabel(ax, {'Installed mass (g)', 'Whiskers show the stated bounds. An open circle marks an unknown uncertainty.'});
end
