"""Conservative position classification before resume-aware question ranking."""

import re

BACKEND_CODES = ["BACKEND_GENERAL", "JAVA_BACKEND", "PYTHON_BACKEND", "GO_BACKEND"]
TEST_ROLE = r"测试|测开|(?<![a-z])(?:qa|sdet)(?![a-z])|quality assurance|test(?:ing)?[ _-]*(?:engineer|lead|manager|development)"
TEST_TOPIC = r"测试用例|自动化测试|接口测试|性能测试|压力测试|安全测试|回归测试|测试策略|缺陷管理|测试覆盖|pytest|unittest|selenium|jmeter|appium|testng"


def source_position_context(source, path):
    # Repository names can explicitly identify the role even when files only name a company.
    return "/".join(filter(None, (source.get("repo"), path)))


def recruitment_positions(title, profile=None):
    text = title.casefold()
    if re.search(TEST_ROLE + r"|数字\s*ic.*验证|soc.*验证|sv[_-]uvm|\buvm\b", text):
        return ["TEST_LEAD" if re.search(r"负责人|经理|主管|lead|manager", text) else "TEST_ENGINEER"]
    if re.search(r"前端|front[ -]?end|web\s*开发", text):
        return ["FRONTEND"]
    if re.search(r"运维|(?<![a-z])sre(?![a-z])|devops|site reliability", text):
        return ["SRE"]
    if re.search(r"算法|algorithm|机器学习|深度学习|数据科学", text):
        return ["AI_ALGORITHM"]
    if re.search(
        r"(?<![a-z])ai(?![a-z])|大模型|(?<![a-z])llm(?![a-z])|(?<![a-z])rag(?![a-z])|agent|人工智能", text
    ):
        return ["AI_APPLICATION"]
    for pattern, code in (
        (r"python", "PYTHON_BACKEND"),
        (r"java(?!script)", "JAVA_BACKEND"),
        (r"golang|(?<![a-z])go(?![a-z])", "GO_BACKEND"),
        (r"c\+\+|\bc/c", "CPP_ENGINEER"),
    ):
        if re.search(pattern, text):
            return [code]
    if re.search(r"后端|back[ -]?end|服务端|研发|软件.*工程师", text):
        skills = " ".join((profile or {}).get("required_skills", [])).casefold()
        for token, code in (("python", "PYTHON_BACKEND"), ("java", "JAVA_BACKEND"), ("golang", "GO_BACKEND")):
            if re.search(re.escape(token) + ("(?!script)" if token == "java" else ""), skills):
                return [code]
        return ["BACKEND_GENERAL"]
    return []


def question_positions(question, path, options):
    if options.get("question_kind") == "BEHAVIORAL":
        return ["GENERAL"]
    codes = None
    for rule in options.get("position_rules", []):
        if re.search(rule["pattern"], path):
            codes = list(rule["positions"])
            break
    if codes is None:
        codes = list(options.get("position_codes", []))
    if not codes:
        families = options.get("job_families", [])
        mapping = {
            "BACKEND": BACKEND_CODES,
            "FRONTEND": ["FRONTEND"],
            "AI": ["AI_APPLICATION", "AI_ALGORITHM"],
            "SRE": ["SRE"],
            "TEST": ["TEST_ENGINEER", "TEST_LEAD"],
            "CPP": ["CPP_ENGINEER"],
        }
        codes = [code for family in families for code in mapping.get(family, [])]
    if not codes:
        codes = inferred_positions(question, path)
    # Shared backend documents contain language-specific questions; avoid assigning Java-only questions to Python roles.
    if set(codes) & set(BACKEND_CODES):
        for pattern, code in (
            (
                r"java(?!script)|(?<![a-z])jvm(?![a-z])|spring|mybatis|synchronized|concurrenthashmap",
                "JAVA_BACKEND",
            ),
            (r"python|asyncio|fastapi|(?<![a-z])gil(?![a-z])|pydantic", "PYTHON_BACKEND"),
            (r"golang|goroutine|(?<![a-z])go(?![a-z])", "GO_BACKEND"),
        ):
            if re.search(pattern, question, flags=re.I):
                return [code]
    return list(dict.fromkeys(codes))


def inferred_positions(question, path):
    """Use explicit role, technology or topic evidence, never company names."""
    text = question.casefold()
    path_codes = recruitment_positions(path)
    if path_codes and path_codes[0] in {"TEST_ENGINEER", "TEST_LEAD"}:
        return path_codes
    if re.search(TEST_TOPIC, text):
        return ["TEST_ENGINEER", "TEST_LEAD"]
    if not path_codes and re.search(r"spring|mybatis", path, re.I):
        path_codes = ["JAVA_BACKEND"]
    for pattern, codes in (
        (r"java(?!script)|(?<![a-z])jvm(?![a-z])|spring|mybatis|synchronized|threadlocal|对象锁|concurrenthashmap|stringbuilder|stringbuffer|countdownlatch|cyclicbarrier", ["JAVA_BACKEND"]),
        (r"python|asyncio|fastapi|(?<![a-z])gil(?![a-z])|pydantic", ["PYTHON_BACKEND"]),
        (r"golang|goroutine|(?<![a-z])go(?![a-z])", ["GO_BACKEND"]),
        (r"c\+\+|\bc/c\b|虚函数|智能指针|(?<![a-z])stl(?![a-z])", ["CPP_ENGINEER"]),
        (r"(?<![a-z])(?:rag|ai|agent|llm|vllm|cot|deepresearch|rope)(?![a-z])|大模型|智能体|提示词|向量检索|知识库|上下文|幻觉|多路召回", ["AI_APPLICATION", "AI_ALGORITHM"]),
        (r"transformer|attention|机器学习|深度学习|梯度|训练模型|特征工程|预训练|微调|(?<![a-z])(?:ppo|dapo|gspo|rlhf|sft|dnn|cnn)(?![a-z])", ["AI_ALGORITHM"]),
        (r"javascript|typescript|react|vue|浏览器|(?<![a-z])css(?![a-z])|(?<![a-z])dom(?![a-z])|前端|(?<![a-z])(?:cors|csrf|xss|es6|es5|ecmascript|flex|grid|undefined|webpack|vite|promise|localstorage)(?![a-z])|border-box|content-box|margin|padding|(?<![a-z])rem(?![a-z])|事件(?:委托|循环|冒泡)|节流|防抖|垂直居中|箭头函数|闭包|原型链|变量提升", ["FRONTEND"]),
        (r"kubernetes|k8s|运维|监控告警|容灾|服务器.*部署", ["SRE", "BACKEND_GENERAL"]),
        (r"mysql|redis|sql|事务|隔离级别|幻读|脏读|可重复读|快照读|mvcc|索引|b\+?树|b\+?数|红黑树|epoll|poll|分布式|微服务|配置中心|注册中心|nacos|sentinel|seata|命令模式", BACKEND_CODES),
        (r"(?<![a-z])http(?![a-z])|(?<![a-z])tcp(?![a-z])|(?<![a-z])udp(?![a-z])|jwt|cookie|session|301.*302|(?<![a-z])git(?![a-z])|(?<![a-z])svn(?![a-z])", [*BACKEND_CODES, "FRONTEND"]),
        (r"二叉树|链表|动态规划|排序|二分|遍历|复杂度|哈希", [*BACKEND_CODES, "FRONTEND", "CPP_ENGINEER", "AI_ALGORITHM"]),
        (r"线程|进程|协程|内存|垃圾回收|页表|堆和栈|堆与栈|\bbcnf\b|数据库范式", [*BACKEND_CODES,"FRONTEND","CPP_ENGINEER","SRE"]),
        (r"死锁|(?<![a-z])(?:socket|https?|linux)(?![a-z])|客户端.*服务端|递归", [*BACKEND_CODES,"FRONTEND","CPP_ENGINEER","SRE"]),
        (r"(?<![a-z])(?:nodejs|node\.js)(?![a-z])|实现.*(?<![a-z])new(?![a-z])", ["FRONTEND"]),
        (r"博客系统|项目架构|接口设计|缓存|(?<![a-z])php(?![a-z])", ["BACKEND_GENERAL"]),
        (r"自我介绍|介绍.*项目|项目.*介绍|团队协作|沟通|冲突|职业规划|为什么.*(?:选择|加入|不来|离开|转行).*(?:公司|岗位|团队|字节|腾讯|阿里|实习)|实验室.*(?:公司|收获)|离职原因", ["GENERAL"]),
    ):
        if re.search(pattern, text):
            return path_codes or list(codes)
    return path_codes
