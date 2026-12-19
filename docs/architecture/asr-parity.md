# 原生识别与已验证热词的一致性

2026-12-19。原始识别权重始终相同，过去进行的是解码热词校准，没有训练出一份新权重。

初版原生迁移保留 modified_beam_search / max_active_paths=4 / hotwords_score=3 / modeling_unit=bpe，但错误地把设置整句作为热词文本传入，例如“你好 skydive”。这与已验证的独立大写 SKYDIVE 不一致，不能以参数名字存在或普通中文成功，代替混合热词效果验证。

同一批20条既有校准录音的原生C API对比：热词为“唤醒 Skydive”15/20，“唤醒 SKYDIVE”15/20，独立“SKYDIVE”20/20，独立小写“skydive”15/20。失败组出现“大夫”误写；独立大写组无该误写。

修复：decoderHotwords 单独提取英文词并转成大写；设置“你好 skydive”和“唤醒 Skydive”都给解码器独立 SKYDIVE，保持原3.0热词分数与其他解码参数。实际触发匹配仍使用用户设置的完整词句，不因为独立热词而放宽触发。纯中文词使用其本身。没有把“大夫”强行替换成 SKYDIVE，也没有更换或微调权重。

回归：20条校准和既有5条验证录音，原音量与0.2倍振幅都保留20/20和5/5，无“大夫”输出；合成“你好 Skydive”得到“你好 SKYDIVE”并命中；用户在原生界面现场说“你好 skydive”，界面实际显示命中。幅度变换是同一录音的回归，不是新独立数据或长期准确率。

代码：Sources/WakeCore/WakeCore.swift 的 decoderHotwords、Sources/SkydiveWake/Resources.swift 和 Sources/CSpeech/Speech.c。测试防止前缀、大小写、无空格导致热词策略再次改变。聚合证据在 docs/validation/native-asr-parity.json，不包含私人音频或原始转写。
