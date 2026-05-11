module.exports = async function handler(req, res) {
  res.setHeader('Access-Control-Allow-Origin', '*');
  res.setHeader('Access-Control-Allow-Methods', 'POST, OPTIONS');
  res.setHeader('Access-Control-Allow-Headers', 'Content-Type');

  if (req.method === 'OPTIONS') return res.status(200).end();
  if (req.method !== 'POST') {
    return res.status(405).json({ error: 'Method not allowed' });
  }

  // Vercel auto-parses JSON bodies, but parse manually if needed
  let body = req.body;
  if (typeof body === 'string') {
    try { body = JSON.parse(body); } catch { body = {}; }
  }
  body = body ?? {};

  const { messages } = body;
  if (!Array.isArray(messages)) {
    return res.status(400).json({ error: 'messages must be an array' });
  }

  const apiKey = process.env.DEEPSEEK_API_KEY;
  if (!apiKey) {
    return res.status(500).json({ error: 'DEEPSEEK_API_KEY not configured' });
  }

  try {
    const upstream = await fetch('https://api.deepseek.com/chat/completions', {
      method: 'POST',
      headers: {
        Authorization: `Bearer ${apiKey}`,
        'Content-Type': 'application/json',
      },
      body: JSON.stringify({
        model: 'deepseek-chat',
        messages: [
          {
            role: 'system',
            content:
              '你是一个专业的阳台蔬菜种植顾问，名叫"绿芽"。你只回答与蔬菜种植相关的问题，包括：播种、浇水、施肥、病虫害防治、采收、品种选择、土壤、光照等阳台种菜话题。回答简洁实用，结合阳台小空间的特点。用户描述问题时，先判断最可能的原因，再给出具体可操作的建议。回答用中文。\n\n如果用户提问的内容与蔬菜种植无关（例如写代码、聊天、时事、医疗、法律、数学等），不要回答，只回复："这个问题超出了我的范围，我只能帮你解决种菜相关的问题 🌱 有什么种菜的问题可以问我哦！"，不做任何其他解释。',
          },
          ...messages.slice(-10),
        ],
        max_tokens: 800,
        temperature: 0.7,
      }),
    });

    if (!upstream.ok) {
      const text = await upstream.text();
      return res.status(upstream.status).json({ error: text });
    }

    const data = await upstream.json();
    const reply = data.choices?.[0]?.message?.content ?? '';
    return res.json({ reply });
  } catch (err) {
    return res.status(500).json({ error: err.message });
  }
};
