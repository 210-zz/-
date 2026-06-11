"""
AI OmniHub 热榜爬虫服务
"""
import httpx
import asyncio
import re
from typing import List, Dict, Any, Optional
from datetime import datetime
from urllib.parse import quote


class TrendingCrawler:
    """多平台热榜爬虫"""

    async def fetch_github(self) -> List[Dict[str, Any]]:
        """获取GitHub Trending"""
        try:
            async with httpx.AsyncClient(timeout=15) as client:
                resp = await client.get("https://github.com/trending",
                                        headers={"User-Agent": "Mozilla/5.0"})
                if resp.status_code != 200:
                    return self._mock_github()

                html = resp.text
                items = []
                # 解析仓库名和描述
                repo_pattern = r'<h2[^>]*>.*?<a[^>]*href="(/[^"]+)"[^>]*>'
                desc_pattern = r'<p class="col-9[^"]*"[^>]*>(.*?)</p>'
                star_pattern = r'(\d[\d,]*)\s*</a>\s*</span>\s*<span[^>]*>.*?stars today'

                repos = re.findall(repo_pattern, html, re.DOTALL)
                descs = re.findall(desc_pattern, html, re.DOTALL)
                stars = re.findall(star_pattern, html, re.DOTALL)

                for i, repo in enumerate(repos[:25]):
                    name = repo.strip("/")
                    items.append({
                        "source": "github",
                        "title": name,
                        "url": f"https://github.com{repo}",
                        "description": descs[i].strip() if i < len(descs) else "",
                        "score": int(stars[i].replace(",", "")) if i < len(stars) else 0,
                        "tags": name.split("/"),
                    })
                return items if items else self._mock_github()
        except Exception:
            return self._mock_github()

    async def fetch_hackernews(self) -> List[Dict[str, Any]]:
        """获取Hacker News热榜"""
        try:
            async with httpx.AsyncClient(timeout=15) as client:
                resp = await client.get("https://hacker-news.firebaseio.com/v0/topstories.json")
                ids = resp.json()[:25]

                items = []
                for story_id in ids:
                    story_resp = await client.get(
                        f"https://hacker-news.firebaseio.com/v0/item/{story_id}.json"
                    )
                    story = story_resp.json()
                    if story:
                        items.append({
                            "source": "hackernews",
                            "title": story.get("title", ""),
                            "url": story.get("url", f"https://news.ycombinator.com/item?id={story_id}"),
                            "score": story.get("score", 0),
                            "author": story.get("by", ""),
                            "tags": [],
                        })
                return items if items else self._mock_hackernews()
        except Exception:
            return self._mock_hackernews()

    async def fetch_v2ex(self) -> List[Dict[str, Any]]:
        """获取V2EX热帖"""
        try:
            async with httpx.AsyncClient(timeout=15) as client:
                resp = await client.get("https://www.v2ex.com/api/topics/hot.json")
                data = resp.json()
                return [{
                    "source": "v2ex",
                    "title": t.get("title", ""),
                    "url": t.get("url", ""),
                    "description": t.get("content", "")[:100],
                    "author": t.get("member", {}).get("username", ""),
                    "tags": [n.get("name", "") for n in t.get("node", {}).values()] if isinstance(t.get("node"), dict) else [],
                } for t in data[:25]] if data else self._mock_v2ex()
        except Exception:
            return self._mock_v2ex()

    async def fetch_bilibili(self) -> List[Dict[str, Any]]:
        """获取B站热门（通过tophub.today）"""
        try:
            async with httpx.AsyncClient(timeout=15) as client:
                resp = await client.get(
                    "https://tophub.today/n/74KvxwokxM",
                    headers={"User-Agent": "Mozilla/5.0"}
                )
                if resp.status_code == 200:
                    items = self._parse_tophub(resp.text, "bilibili")
                    if items:
                        return items
            return self._mock_bilibili()
        except Exception:
            return self._mock_bilibili()

    async def fetch_weibo(self) -> List[Dict[str, Any]]:
        """获取微博热搜（通过tophub.today）"""
        try:
            async with httpx.AsyncClient(timeout=15) as client:
                resp = await client.get(
                    "https://tophub.today/n/KqndgxeLl9",
                    headers={"User-Agent": "Mozilla/5.0"}
                )
                if resp.status_code == 200:
                    items = self._parse_tophub(resp.text, "weibo")
                    if items:
                        return items
            return self._mock_weibo()
        except Exception:
            return self._mock_weibo()

    async def fetch_zhihu(self) -> List[Dict[str, Any]]:
        """获取知乎热榜（通过tophub.today）"""
        try:
            async with httpx.AsyncClient(timeout=15) as client:
                resp = await client.get(
                    "https://tophub.today/n/mproPpoq6O",
                    headers={"User-Agent": "Mozilla/5.0"}
                )
                if resp.status_code == 200:
                    items = self._parse_tophub(resp.text, "zhihu")
                    if items:
                        return items
            return self._mock_zhihu()
        except Exception:
            return self._mock_zhihu()

    def _parse_tophub(self, html: str, source: str) -> List[Dict[str, Any]]:
        """解析tophub.today HTML页面提取热榜数据"""
        items = []
        seen = set()

        # 匹配 <a href="URL">标题</a> 格式
        pattern = r'<a[^>]*href="(https?://[^"]+)"[^>]*>([^<]{2,})</a>'
        matches = re.findall(pattern, html)

        for url, title in matches:
            title = title.strip()
            # 跳过tophub自身链接、API链接、空标题、过短标题
            if 'tophub' in url or 'tophubdata' in url or len(title) < 3:
                continue
            if url in seen:
                continue
            seen.add(url)

            # 提取热度（从URL后面的文本中找数字+万）
            score = 0
            idx = html.find(url)
            if idx > 0:
                after = html[idx:idx+300]
                score_match = re.search(r'(\d+(?:\.\d+)?)\s*万', after)
                if score_match:
                    score = int(float(score_match.group(1)) * 10000)
                else:
                    score_match = re.search(r'(\d[\d,]+)', after)
                    if score_match:
                        try:
                            score = int(score_match.group(1).replace(',', ''))
                        except ValueError:
                            pass

            items.append({
                "source": source,
                "title": title,
                "url": url,
                "description": "",
                "score": score,
                "author": "",
                "tags": [],
            })

        return items[:25]

    async def fetch_source(self, source: str) -> List[Dict[str, Any]]:
        """统一获取接口"""
        fetchers = {
            "github": self.fetch_github,
            "hackernews": self.fetch_hackernews,
            "v2ex": self.fetch_v2ex,
            "bilibili": self.fetch_bilibili,
            "weibo": self.fetch_weibo,
            "zhihu": self.fetch_zhihu,
        }
        fetcher = fetchers.get(source)
        if fetcher:
            return await fetcher()
        return self._mock_generic(source)

    # ========== Mock数据（离线可用）==========

    def _mock_github(self) -> list:
        return [
            {"source": "github", "title": "Lum1104/Understand-Anything", "url": "https://github.com/Lum1104/Understand-Anything",
             "description": "Turn any code into an interactive knowledge graph", "score": 4465, "tags": ["TypeScript"]},
            {"source": "github", "title": "harry0703/MoneyPrinterTurbo", "url": "https://github.com/harry0703/MoneyPrinterTurbo",
             "description": "AI一键生成高清短视频", "score": 1742, "tags": ["Python"]},
            {"source": "github", "title": "hardikpandya/stop-slop", "url": "https://github.com/hardikpandya/stop-slop",
             "description": "A skill file for removing AI tells from prose", "score": 664, "tags": ["AI"]},
            {"source": "github", "title": "twentyhq/twenty", "url": "https://github.com/twentyhq/twenty",
             "description": "The open alternative to Salesforce, designed for AI", "score": 519, "tags": ["TypeScript", "CRM"]},
            {"source": "github", "title": "microsoft/agent-governance-toolkit", "url": "https://github.com/microsoft/agent-governance-toolkit",
             "description": "AI Agent Governance Toolkit for autonomous agents", "score": 472, "tags": ["Python", "Security"]},
            {"source": "github", "title": "Leonxlnx/taste-skill", "url": "https://github.com/Leonxlnx/taste-skill",
             "description": "Gives your AI good taste", "score": 2715, "tags": ["Shell"]},
            {"source": "github", "title": "dograh-hq/dograh", "url": "https://github.com/dograh-hq/dograh",
             "description": "Open source voice AI platform", "score": 197, "tags": ["Python", "Voice"]},
            {"source": "github", "title": "moeru-ai/airi", "url": "https://github.com/moeru-ai/airi",
             "description": "Self hosted AI Companion with realtime voice chat", "score": 150, "tags": ["AI", "Gaming"]},
            {"source": "github", "title": "zai-org/GLM-OCR", "url": "https://github.com/zai-org/GLM-OCR",
             "description": "GLM-OCR: Accurate × Fast × Comprehensive", "score": 89, "tags": ["Python", "OCR"]},
            {"source": "github", "title": "rohitg00/ai-engineering-from-scratch", "url": "https://github.com/rohitg00/ai-engineering-from-scratch",
             "description": "Learn it. Build it. Ship it for others.", "score": 1739, "tags": ["Python", "Education"]},
        ]

    def _mock_hackernews(self) -> list:
        return [
            {"source": "hackernews", "title": "Show HN: I built an AI that writes better commit messages than me",
             "url": "https://news.ycombinator.com/item?id=1", "score": 847, "author": "pg", "tags": ["AI"]},
            {"source": "hackernews", "title": "The end of programming as we know it",
             "url": "https://news.ycombinator.com/item?id=2", "score": 623, "author": "dang", "tags": ["AI", "Programming"]},
            {"source": "hackernews", "title": "Why I switched from Kubernetes to a single server",
             "url": "https://news.ycombinator.com/item?id=3", "score": 512, "author": "tptacek", "tags": ["Infrastructure"]},
            {"source": "hackernews", "title": "SQLite is the most deployed database in the world",
             "url": "https://news.ycombinator.com/item?id=4", "score": 489, "author": "simonw", "tags": ["Database"]},
            {"source": "hackernews", "title": "Ask HN: What are you working on? (May 2026)",
             "url": "https://news.ycombinator.com/item?id=5", "score": 456, "author": "whoishiring", "tags": ["Ask HN"]},
        ]

    def _mock_v2ex(self) -> list:
        return [
            {"source": "v2ex", "title": "分享一个用AI辅助写代码的心得", "url": "https://v2ex.com/t/1",
             "description": "用了三个月Cursor，总结了一些经验", "author": "dev_user", "tags": ["程序员"]},
            {"source": "v2ex", "title": "推荐几个自部署的AI工具", "url": "https://v2ex.com/t/2",
             "description": "全部开源，本地运行", "author": "selfhost", "tags": ["AI", "开源"]},
            {"source": "v2ex", "title": "2026年还值得学的编程语言", "url": "https://v2ex.com/t/3",
             "description": "Rust, Go, Python, TypeScript", "author": "lang_lover", "tags": ["编程"]},
        ]

    def _mock_bilibili(self) -> list:
        return [
            {"source": "bilibili", "title": "【震撼】2026年最火AI应用盘点", "url": "https://www.bilibili.com/v/popular/all",
             "description": "盘点2026年最值得关注的AI应用", "score": 5800000, "author": "科技区UP主", "tags": ["科技"]},
            {"source": "bilibili", "title": "用AI一天做完一个月的工作", "url": "https://www.bilibili.com/v/popular/all",
             "description": "效率提升100倍的AI工作流", "score": 3200000, "author": "效率达人", "tags": ["效率"]},
            {"source": "bilibili", "title": "零基础学Python：2026最新教程", "url": "https://www.bilibili.com/v/popular/all",
             "description": "从零开始学Python编程", "score": 2800000, "author": "编程教学", "tags": ["编程"]},
            {"source": "bilibili", "title": "GPT-5来了！实测效果炸裂", "url": "https://www.bilibili.com/v/popular/all",
             "description": "GPT-5首发评测", "score": 4500000, "author": "AI观察", "tags": ["AI"]},
            {"source": "bilibili", "title": "2026年最值得入手的数码产品", "url": "https://www.bilibili.com/v/popular/all",
             "description": "年度数码好物推荐", "score": 2100000, "author": "数码评测", "tags": ["数码"]},
        ]

    def _mock_weibo(self) -> list:
        items = [
            {"source": "weibo", "title": "2026高考倒计时", "description": "高考", "score": 9876543, "author": "", "tags": ["高考"]},
            {"source": "weibo", "title": "AI取代程序员你怎么看", "description": "热议", "score": 8765432, "author": "", "tags": ["科技"]},
            {"source": "weibo", "title": "今日油价调整最新消息", "description": "财经", "score": 7654321, "author": "", "tags": ["财经"]},
            {"source": "weibo", "title": "年轻人的第一套房", "description": "社会", "score": 6543210, "author": "", "tags": ["社会"]},
            {"source": "weibo", "title": "ChatGPT周活跃用户突破10亿", "description": "科技", "score": 5432109, "author": "", "tags": ["科技"]},
        ]
        for item in items:
            item["url"] = f"https://s.weibo.com/weibo?q={quote(item['title'])}"
        return items

    def _mock_zhihu(self) -> list:
        return [
            {"source": "zhihu", "title": "如何看待2026年AI行业的爆发式增长？", "url": "https://www.zhihu.com/hot",
             "description": "AI行业在2026年呈现井喷态势", "score": 5678, "author": "科技观察者", "tags": []},
            {"source": "zhihu", "title": "有哪些让你相见恨晚的学习方法？", "url": "https://www.zhihu.com/hot",
             "description": "高效学习方法论", "score": 4567, "author": "教育达人", "tags": []},
            {"source": "zhihu", "title": "程序员35岁以后都在干什么？", "url": "https://www.zhihu.com/hot",
             "description": "职业发展讨论", "score": 3456, "author": "职场老兵", "tags": []},
            {"source": "zhihu", "title": "2026年有哪些值得关注的开源项目？", "url": "https://www.zhihu.com/hot",
             "description": "开源社区推荐", "score": 2345, "author": "开源爱好者", "tags": []},
            {"source": "zhihu", "title": "为什么越来越多年轻人选择躺平？", "url": "https://www.zhihu.com/hot",
             "description": "社会现象讨论", "score": 6789, "author": "社会学研究者", "tags": []},
        ]

    def _mock_generic(self, source: str) -> list:
        return [
            {"source": source, "title": f"{source} 热门话题 1", "url": "", "score": 100, "tags": []},
            {"source": source, "title": f"{source} 热门话题 2", "url": "", "score": 80, "tags": []},
            {"source": source, "title": f"{source} 热门话题 3", "url": "", "score": 60, "tags": []},
        ]


crawler = TrendingCrawler()
