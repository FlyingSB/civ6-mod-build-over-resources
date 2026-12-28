# 资源共建 | Build Over Resources

<img src="artwork/BOR-icon-v1.png" alt="六边形地块上方是神殿，下方保留着钻石" width="180" align="right">

**资源共建** 是《文明 VI》的玩法模组。即使地块上的资源已经揭示，你仍可以在上面建造区域或世界奇观，并保留资源。

例如，你可以把学院建在铁矿上，把港口建在珍珠上，也可以在建成的区域或奇观下发掘文物。

## 游戏规则

- **7 种战略资源**：马、铁、硝石、煤、石油、铝和铀。建成后由游戏结算资源供应。
- **28 种天然奢侈资源**：建成后可提供宜居度，也可用于交易。重复副本遵循原版规则。
- **历史古迹与海难遗址**：施工和完工时保留遗址，考古学家发掘后正常取得文物，遗址随之消失。

地形和相邻条件仍然有效。开工会拆除原有改良设施，施工期间资源供应可能暂时中断。建造者不能主动收获上述资源，奖励资源仍按原版规则处理。

## 手动安装（Windows）

1. 在 GitHub 点击 **Code → Download ZIP**，解压下载的文件。
2. 将其中的 [`BuildOverResources`](BuildOverResources/) 文件夹复制到 `文档\My Games\Sid Meier's Civilization VI\Mods\`。
3. 确认文件路径为 `Mods\BuildOverResources\BOR.modinfo`。启动游戏，在 **额外内容 → 模组** 中启用 **资源共建**。

从旧版 BOSR 升级时，请先将 `BuildOverStrategicResources` 移出 Mods。两个版本使用同一个模组 ID，只能保留一个。

## 兼容性

已在 Windows 版《风云变幻》DX12 单人游戏中测试。多人同步及与其他修改资源收获或区域选址的模组共同使用时的表现尚未验证。

---

## English

**Build Over Resources** lets you place districts and world wonders on revealed resources in *Civilization VI*. It preserves all seven strategic resources, 28 natural luxuries, antiquity sites, and shipwrecks. Archaeologists can still excavate covered sites. Normal placement requirements and bonus resource harvesting rules still apply.

Construction removes existing tile improvements, so resource supply may pause until completion.

**Windows installation:** Download and extract the repository ZIP. Copy only the `BuildOverResources` folder into `Documents\My Games\Sid Meier's Civilization VI\Mods\`, then enable the mod under **Additional Content → Mods**. Remove the older `BuildOverStrategicResources` folder first if installed. Both versions share a mod ID.

Tested in *Gathering Storm* single-player on Windows with DirectX 12. Multiplayer compatibility is unverified.
