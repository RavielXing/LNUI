-- 血 DK 手法引擎：纯计算（状态 → 主推 + 备选），不碰任何游戏接口，离线对拍用（scripts/gi_blood_rot_parity_test.py）。
-- 数据见 BloodRotData.lua（p2_export.py 生成）。
local T = {}
GearInsight_BloodRotTree = T

-- x = { rp = …, runes = …, … }（键 = D.FEAT）→ 概率表 p（顺序 = D.LABELS）
function T.Leaf(D, x)
    local n = 1
    for _ = 1, 64 do
        local node = D.NODES[n]
        if not node then return nil end
        if node.leaf then return node end
        local v = tonumber(x[D.FEAT[node.f]]) or 0
        n = (v <= node.th) and node.l or node.r
    end
    return nil
end

-- 返回 主推标签, 主推概率, 备选标签, 备选概率（备选只在概率 ≥ 主推一半时给，差太多不显示，避免「猜错比不显示更糟」）
function T.Predict(D, x)
    local leaf = T.Leaf(D, x)
    if not leaf then return nil end
    local a, pa, b, pb = nil, -1, nil, -1
    for i, p in ipairs(leaf.p) do
        if p > pa then b, pb = a, pa; a, pa = D.LABELS[i], p
        elseif p > pb then b, pb = D.LABELS[i], p end
    end
    if pb < pa * 0.5 then b, pb = nil, 0 end
    return a, pa, b, pb
end

-- 这次走过的分支（10-10 钉板「依据」）：从根到叶子每一步 { feat = 特征名, th = 阈值, le = 是否走了 <= 那边, v = 当时的值, depth }。
--   同一个特征出现多次只留最紧的那条（离叶子最近的），顺序按第一次出现的深度（越靠根越关键）
function T.Path(D, x)
    local out, seen, n = {}, {}, 1
    for depth = 1, 64 do
        local node = D.NODES[n]
        if not node or node.leaf then break end
        local feat = D.FEAT[node.f]
        local v = tonumber(x[feat]) or 0
        local le = v <= node.th
        local step = { feat = feat, th = node.th, le = le, v = v, depth = depth }
        if seen[feat] then step.depth = out[seen[feat]].depth; out[seen[feat]] = step
        else out[#out + 1] = step; seen[feat] = #out end
        n = le and node.l or node.r
    end
    return out
end
