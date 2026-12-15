<div align="center">

# Personal Finance | DevOps Project

<p>
  <a href="https://github.com/daniilshpak/personal-finance-devops/actions/workflows/ci.yml"><img src="https://github.com/daniilshpak/personal-finance-devops/actions/workflows/ci.yml/badge.svg?branch=main" height="20" alt="CI Status"></a>&nbsp;&nbsp;
  <a href="https://github.com/daniilshpak/personal-finance-devops/actions/workflows/security-scan.yml"><img src="https://github.com/daniilshpak/personal-finance-devops/actions/workflows/security-scan.yml/badge.svg?branch=main" height="20" alt="Security Scan Status"></a>
</p>

<h3>End-to-end DevOps implementation for a full-stack personal finance application deployed on Microsoft Azure.</h3>

The project focuses on **infrastructure automation, containerization, Kubernetes orchestration, secure CI/CD, GitOps, observability, and operational reliability.**

<p>
  <img src="https://img.shields.io/badge/Azure-0078D4?style=for-the-badge&logo=microsoftazure&logoColor=white" height="30" alt="Azure">
  <img src="https://img.shields.io/badge/Terraform-844FBA?style=for-the-badge&logo=terraform&logoColor=white" height="30" alt="Terraform">
  <img src="https://img.shields.io/badge/Kubernetes-326CE5?style=for-the-badge&logo=kubernetes&logoColor=white" height="30" alt="Kubernetes">
  <img src="https://img.shields.io/badge/Docker-2496ED?style=for-the-badge&logo=docker&logoColor=white" height="30" alt="Docker">
  <img src="https://img.shields.io/badge/GitHub_Actions-2088FF?style=for-the-badge&logo=githubactions&logoColor=white" height="30" alt="GitHub Actions">
  <img src="https://img.shields.io/badge/Argo_CD-EF7B4D?style=for-the-badge&logo=argo&logoColor=white" height="30" alt="Argo CD">
  <img src="https://img.shields.io/badge/Helm-0F1689?style=for-the-badge&logo=helm&logoColor=white" height="30" alt="Helm">
  <br>
  <img src="https://img.shields.io/badge/Prometheus-E6522C?style=for-the-badge&logo=prometheus&logoColor=white" height="30" alt="Prometheus">
  <img src="https://img.shields.io/badge/Grafana-F46800?style=for-the-badge&logo=grafana&logoColor=white" height="30" alt="Grafana">
</p>

</div>

## 📊 Key Results

| Metric | Result |
| --- | --- |
| GitOps loop prevention | 72% shorter workflow — 4m 20s → 1m 14s for image-tag-only updates |
| Selective frontend builds | 70% shorter build job — 120s → 36s |
| Load testing | 204,236 HTTP requests across local and Azure environments |
| HTTP request failure rate | 0% during recorded load tests |
| Azure response time (p95) | 91.91 ms under tested load |
| Local response time (p95) | 12.14 ms under tested load |
| Horizontal autoscaling | 1–5 backend replicas, including automatic scale-down |
| Container security | All three application images passed HIGH and CRITICAL vulnerability checks during validation |

> CI/CD improvements were measured during separate optimization stages. Performance results reflect specific test scenarios rather than maximum system capacity.

## 🎯 Project Scope

My contribution focuses on the **end-to-end DevOps implementation** of an existing open-source application, rather than its business functionality.

- **Infrastructure automation** — Azure resource provisioning and Kubernetes deployments.
- **Continuous delivery** — secure CI/CD and GitOps-based application delivery.
- **Cloud security** — private networking, workload identities, and centralized secret management.
- **Observability and reliability** — monitoring, alerting, and operational safeguards.
- **Practical validation** — performance testing, autoscaling, and infrastructure behavior.

## 🏗️ Architecture

### Application Infrastructure

The application runs on Azure Kubernetes Service with HTTPS ingress, private database connectivity, centralized secret management, and integrated monitoring.

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="docs/images/azure-architecture-dark.svg">
    <source media="(prefers-color-scheme: light)" srcset="docs/images/azure-architecture-light.svg">
    <img alt="Personal Finance Azure Architecture" src="docs/images/azure-architecture-light.svg" width="100%">
  </picture>
</p>

<p align="center">
  <sub>🔍 <a href="https://viewer.diagrams.net/?tags=%7B%7D&lightbox=1&viewer-ui=modern&highlight=0000ff&layers=1&nav=1&title=12V&dark=auto#R7X1rV+JKE+6vmbXO+fC6clX5iIBO3HQYJOjEbxCYmADiQRCSX3/qqeqEi8xst3sUx/fda9wht0533bqquqr6i12brH4k4+EXu/HFqH6xDPyza4OkF896Ezq5703oZv2LZVXzxWxIV6qz6C6ZD6M5n1p0JRnIEwZONxsqmpusLma9hzs1HQzHdGWwkuftiuFIC4NMrljGiSFX4tlWq3Khk+S6M2ZxdZEMho/6mlyaT6fjefKwfTGa3t9Tl7eu9Waz6XL7sR/T8WDrwkMvHj670Il64+dXb5LB/E4PzKw46xtfh0l8Ny8G6Lpyp9+LRvFsurjXH/xi2T/4P7k96RWN6ZE+3vUG0+UvAV2Aezadzn96e42T2nA83sUe/n/+z98twTAb3s//fXPzZD4ePm9Sf+VxnhXgnw9XdO/sbj4Z0wWTfvbGSXxPvyN6azijC0/D2TwhhFX1jUkyGOD1syWouPPQi9DWkuiTrv2Y3s/Pe5NkDHqszpLeWF+sTcfTGX/TNh3Lsc/09Y7uCz5dXBIidY9xiTv81BsvdIe/DWeP0/seBnue3PfuI3DUl5Ma+Oqn/IUhDFcbMPg1QDe4bjidDOezjM7vNojw1Do6lpaXmzTrapTpL+E3TjVrmubRqeYbzTNx2fpLEU3PaFz/Y5J4XPQ/NFU4J657XNmhCuMZVdjGPqqoPjyMqTfzZHpPN2aL+3kyGWpYNKwvp8aXqoDY6AwjoZJoPF0MAJ/7H7Pe43y20PSy551W/3E4e+r1k3Eyz96GopzKkfvPSariHDkHJKleXnLYr+mJpfRwoGmJgD0dDTdQb7nH9pkLKptFBZo14pPxuHjwfno/LN8u5gr7yN1HD2+DJPPUNo6sZ1iySJ5tYcl2dzif8HRyaDzdDXuDf46rNUbM0x18bCJuG6UaUzsMrifn52J/r3RAoyREkvu4OfwxLxh/QxBYJ/sQr7zaVavTOg8wD9x2rxpvQwnu8dGx84wQHGebW+0T4uptSjgxj8wDUsLT/XD+b4jA3se+x86Jc3omOBv0Hu/K93DyrTenCQMzBE1+hvvxePrYLeflDVSax0ZlC5cnxvEWJq1TuxAFB8PkW7B0icw3Yem/5V/Ns8a1dxV0q0365TeCm9bVX/Tr/1z7w/n/fU+Gdivbgt20Trb52XKdo9NDanW90eNvmICN05NGpfp3E/Dmg7jegnyeAxLWgXnYqTyflU3jxNzm4MIy1rizj92DKuSEurdg4BJFH2ZOLnj6r+5Z44rYudGhk07j6tqr4fL/qf7VeVeuPrGOtwmjoJ6CMOyTI+eQlDHt/w6mrh0fV03rBUxdPrjN1PZhmdp1rD3zcqWyw9SVk10Vy7JPD6ptE/begq9LLB1mYm6dgWOrZ17TC0Ie/HFv8sBPGtVm4yrw/It3nZpP7S1CODWf6do0BRzZh+Tj+Y9/RQTWcyIo8fqM208qrnl2qoX0FteCjd6Na2n+KQycTQu5UJv2uzGs08pBraL5jySavgRVj3e9B/xMJuzVPuNj9fFBHONmcYV+D3rz3he7KqfW+eNT/MU6W03oq7VvX33rNjtz+jerRZQbSe/rlRHVp09Ne2APMtdWmfsUTaInlVaXqlbJB5Mo8b7ePtx+H9T6dlzx0mqsatWVSuNYBZ7jpc4ptTfp3awem98vzf5Ft+JNrq3bG/fp9qKdfEtXy/D71dS7aFe8kWH7meP69Ubs19sL/3uY+4njqPxW+fVwoXLP8Oph1kxHq9Z5mNG9Zat+edwP8E0vvp2MH/t1I/Hy69S/uB77He9pp31HdRxDdao45tTuo8obCz9VeTNoOM20vdmuatXpXtmXhzmNa+klMpZvHS/161VDXXiZlxAfn337enY3uIjjW+pBEDRWzdQzVEJPJE7uj5Y4On5StVTNsf389kalatEK2qugXj5rNtNupmz5UhBENo2Ue+tTb/38ehMKFt0zfVtDaLLMaUSWCiKCeoxeO8OJsfTq1cS7uH3oXywrXqLMML8a3wbdpJk7p00rQq8Fh/SrFoOM8O+92PH4dI+/an2xNGvcwo9YqECGfWjR+aGd1S9cwrCtfagOhrNZ78d0NnkbnO93JVvH26astas32SekNh0W5Y+L/kdF+AtXJ6y9a1bezhLD8Rj978/oV4xfBG4ssA7earXKOLKeK1B/SxAOTeWH1KMXj4TKd9OfSlf2gfUn0zrag6tf60/HZLAe0hcJTP2BGpTR4j8Pc/RFVOo2/Ullcdvx4si+yvrWfAw9RAWh43fbK9JN8sHXy6ee1Z0PrPGItBFqTVHrvhFNKrPbjvnYu3HHvUnloZ8aCV0z+xPWwdLe98uUdLM45B6QhpGcpcPASFr4Fj3rJ890qRVpLBnpaHNlN+i3PifNZZD6PvU+8ydxTprJXGXVld+NV+p6GgdBl/Qpf6ryeK8W8vG1D7jkD+qAAUF/Xv2jy4KVYWgZZwjhKQTtB1FFTqzjw3rVgf/PqozcDGlcRjROMKi3YXv76OQ53/891kkBPSTSxy/C93+htuEY5g6qDq1wjPv/Uzf+Rt3YVCOgMuRevW16dTg28IffKlbpVW+vayXDUz36CwI83cgGKX7L9X69O/dvjLnfqVIrpGzcGKtWxzCbAV/HNbknLdcq99/S5VNk395/+6AOENdwjiofSwUZf+xovX+lgDSnWB4xqJuI3zyo7uEYJx9L9Rj3P6vi8W3RHydkgBjUvQKYh1E9niH9wJpHch+/n+pRxgd8RNXDNu2jbeXj1Dj9YMoHYesP1D62louii3OjV1svs5AecKduFPSN0bfOpe/zwsnI8XgxJDbDvLto1au2V6e2girdC+l3e6HqI4u0g2UzHVl+VnWbacPAM37HWfp1b+7XHJe+Gbc6zoramet3qd3RQgXKaXYcq9WpLptBY+EHo1UTz5EWoRLHVvVw3kyVoW4aeTMNTdWpFscl96NmZM20i8UZQ9WvH5uBou+rFek6GS8ITbDoE5Pe06C+q5iXlui9JsGJNDFqq+H4N7xoZKmAYMNj9rIwUAs/7bqkH+ljVb9L50Fo0PsrNdGLTdRHfq9+eac6jkO/4/K4/t7KTwz5Hlw11L7Ko7mfOWarPrhTmWPR2OPyKO/N6dz08xHBoJr1awaNi2BTH8X0HrV/i+9l/Hxx1O8RjHJe4gsIJoQHVe8C1laYF3jp7uAlmq9xynixmwHhnTQ7gvFK0bNED3hn2QoaxbN5MxAc4pvSbjuWdtUc7fqgOX63rc+dTKUR+rnw63EOuLR4oY76V1d2v+YY9Cy+S3BuEG6rluAiNAQXobHGhbdQNM4mlhpT/5Fon3AQYYmRcN61WxcNs5m2bcJzcRSa6eC8Yfg1g74zfmymXsZwDWisKcbThrZrURuGP1FCb1kVfSE+Y/pz6WjTe66PMXVA822jdbEkuDf4GtMvwYbuYfxYWhXayNtxeSxxNSL6rVKfQ6JZHGND6LW9QT8jW57pukR3pGk7uZK2V9LHGG1kTGfMI6OMjjbGTTS6IrgBz0TjV4p+E2y7kAPEs7Hr3zCcXOLd4qjhZOA8x3lAsCbeJ80/pjbDFckJ0KZNbc25/Q5oO7RUYvB94Jr4bc7fTC8fGRaBtyLcLIXnhC/1eHHU/FwF7tF2poIB8XODYBtZgtOqG2aG4CMB31dxpPMoI8sD+DDoSDTRcECXft1/FHzQNWqHZJXDC78Z2ULgO5EptsCLj0UfgAuDxr9imWYtFyKHqC2Sj/S9pZ8BNkQPsphM34sIPg2CaYOepff5/LzXDzwbz1HbJBsJZ6MljkxrRKvgAfA19dkjmdLI1IRxYQmN8nEDFw3ISuK/O0X8Su17xKsRZFGux2L4LNP4WMjHHDRA/QVcWYYI3mLIkFUruBa6zKpaTgpv4Ts+FrmBB5GPSz/1iD/Am6Gr5aOl5aO1JR/TBvXr7JFkP43Py5oBxublxI8/kcVEqwlgDbqp7nsGPEL8i2e6DvgM8rMVEC0SnFV+J/JTzw3lGNDHAHxctYtFenaF2zSX5s5fH83+rNjmkbmj5RzaACU15/NaoMGsN/yRjN7T8rQNa1e1NbeXPQ5uexLKP6vxeTVdzNnMMr7UrC9nZP8ZQbPznkboC/B/YDP0xyty+T6nFWobW4gybWPbO3jo0Igfwz/dAi0CFjnILz1vtLu3NVwPrXEWWquxd+E7dM/ya14c2iNqI8SCeUbXVggw3Ou1XkLPgm+7mV6mpHssSEdckO5AOgjplaSPwq4hPZH0R9IPWI9knZx0tjY9xzo27LIV2xcd1pcy0oegx2R8L0EbHukVDbTnwm6l5wy2XxODrrf1dyK2ncgeIN2zi37AzqDf0NVGpBsbpI/C7orQH3zHFV1pJPpNR/dN+k62BLcdF2MQXS+aw37iNnENoQGkj/NzZP9SW7DHcH8h9kAD+rqB98rrNbQ74ufbebyATis6MNly0qb8Tq9gZ6P/sE9gZ3MQZOtCUT89wA795P7BZ0C6HGAMWzTmbzKc8EwM+JCeFgFu9Az0ZrKHEwcrC4BxDBjTb4vvMfzkXe5vUi3hIG1ARyQ9LwCMqwxj+haPnfoAGMcC4yrDGKsXPF6GcVXDmPs+19/WuKwKLjPAKV6QDk3v4xrs/RB9B+z0GEcMT36PbZGGjLnjsI8E7zIME8bxAvo23TcLmoM9JzYO9QU2NT1PeHWiDLiBz6Q937w+HBku3gcumukghf0KevXZ1u3C1nOgiyM8hGxE2Mi5pmeNJzVnDqoDv7AtPJxnYp8RTZI+7nP/vIXYdm2Mz9G84zIdBVWMfyW2cHsufNfQ9MtjzJh/Er6Oc7bZfe6LwtEdSqhwDjsmZBjFbHM0BTcMf9AzfBLiP4kAA3xPvo0+C45c9kGQHdBkXuZg3znfS6Q9GhPskLngN2TbFPhq8fjEnmUeYttOYXya19RC7H7ui828DFpgHonZVmVYa/5k/oP9mQh/gk+oX6AF0G/Rr1j3OeY+p9p2TPAMZBbe9cC7GeOoVrUEBvgm+4kEhkyPUSwwbYgPjfvK49nAL3j17LhP/KrYhvZT4UHgATwQxcLbTDMrphnYT4zzCHAwhDbiNT+yzcZyw9T4gv01lz567BfgsWQMd/TZYJ/S/YPv0/hb4MkLJfIIdMb4ieBHMjSdOdxvlmMNwMJimICH0B7TVVWud/AtfmchvgG+74K/fLalo7mMj8ZvP8wlDJ34OLhOue9kgwvfsuzWfgqWU1r2MI1IX9A3lr3iyxTbGfxezTTOVgzXWrWQX5nGKcua8j7Ll/PjPr4beNRH9KWh+U38nxoOm99iOmyy/W5oeVFdiG08msu3Gnru6MYyp+hvMX2hDzwH5Oy7ZZ5ims2IFy3MKYT7LMxZlmSQ3TJPdPV4SKYybTBeZd5L4RthvnL1PMm8zrBnXsAYChigXzwnYaVY0+8Ic1hONnqm54BVn/0WREvi29Jzl8zT4msWOtRzitA7jwm4YXjFAi/Ahce70roAy4BNWuTUBIKrf8My0RbcYy5Qem7WuE41rnne0XoF38OzNCb2YWHe6cYyz3voa6Z50RTeMngu4TC+GsuDHHBoMTwgG1TBaxbjD7zFMsiTsTA9M95ZDyGcUXuhEebVeYmnDPIZc15Xz1ksU4RmaizjAU9Ly8aVnlNNTZPM+9SmvK/1I5/np3bhz6S+6vtdtRLZE5lMK4TPlszL0BdI3ngOwwM+ZYv9x4wHkt2YpyCDHc1/Mk8JHlmu+jWZN0Q/CdGHTOQO94HGSjwOec3yi2kdMQ3gTaHTklbAIwpzg8H6QsZ+dLfEDcteDV/22TPvzAu8NWWecn2mr1EeCr0IHFiuRgWPxkIjxsqraZwlmv+YVkPxpWd63iceXc+PSvM987XD8ms9v5qAB48R9F7yPcbOfV2I7xe0U+pgIvvvH6BnAkcWza+Zx/K8vRC/K+uyRqHnMr+JH1fLGgMyw1zrb5j3RE/ivnWq+n5XdKka9DNP63M0d6Zot8rf1nLaFlqHvxx6b1fgSHgZctjr8ul27Z/78vEiREzHruyEiDiOc1Q5rL3+eR105zN6Yng/eFcPnbld8sOkIeysPbvWgVNKfww/rYdu2IvmXzb8c36c3K/e1UP3AvyfWEf2AdHff0cXnWWf2s75n+qiO7Hcg7ro+n+8i247SOTSjCbLqWc1HtZBIqRwB11SWOLMv5HFNg4YqUfl4h3yfFVOSkJjCYN9pTjolIzZ/JYNnlZ9ZLJiV4/YeGhBUcqw0MlGkOvzIqtnDNIuMnUdMhpl8T9oi2MhiMWY4eAFj/vDRnp69QjFswVFkYyIVqCMMJC+oU/lQjcrjFUsoC/79baLsTRZcR3lsuAbuz4bWLzgCwPGFCOj6vrrc+7jdYrs36ositfFmMRCOBRfnx0rCMqIYeRm/tcpL0juh7FXwlixMRBjYT4jpRaBAJbPgSeAnWe2YdQH4YoNCz4Wi7EhFNQljCplLGE0w5ECh4HbukCbHgJpiuPm4rfps1Hbzvv17hIL7fxtBHbkVynndnO+uGI8+XkIhZOObPxarNgFI5PehQFJSiK+OQJ9wCGyFOcGH4tF6pX0U8P4/ldwUc/gAoWyxYEl17pvBhaP2eHl12N2Yqk0zAraYIOjfq78FEEnyPBuLNkRod9VqXKEDruuBCOxcw+OVVsF14qV8ICVXReBNq2bpYkFaGorbgEXedcMM3qWAw88wMbkYJMcdIm+wLiIVv53GeftxfUkomP/Yry4vTnPruzLu9uL8bh/3457N+2KN2kQn8arbx0vh+FMyjbO4QZHIMPKD8DHI9yHsm3Sd3CO+zDmDYJB4l0MsvDm6uH2xjWuv17e9e/9Sd++nBMcjWhyvois1d3gojslfgSNZT7xTDOIcu5nZxRHln/Xp/sw6Ft1BFGMttu8cR8GX1XFu7/Ob79fBoS79LZbWVx/98csR+yrp6h2lg8uKsvmjf/Uv6hkHHRmhI6f+xeFK983+nY17lu3k8i6NugJgpqEutP1eWhVHvu2hxx7osO7mjLaQinS+tPt5Ja+ThBDOFce7X+PqLHIitvzHlF4e/97jYarRt3976WNn7xzfq5Gns7AWz30J9d30WgNtW/pikP3w++XXwkLo97N9WJQO3vAUkaYePGw3kCo/5LD1To4p3ZTcGQ3VxmdB7jvwWw2+X6A+0SBaewQl9yXbZ5f0Tfd/HZSyfoBTU9CAY/h96vxXzAxEfaUtsk8NGy4QYmDH2g8aXizGv8FaR7EJnHFw3ab14ve96ucOdO6zrqkZ4bW9bf+mCig4/0MmwgWS15DBz7Cj/a86QeXZ6reNn7xZt7I976ZXtX8vO3+/M1WUN3bW390Xruit8vkhudYrP+Kn1XBzxmcWIr5l/nZgFPBD7oFP7NDzGfqYn5en38Mft7kHJqvvX1cYLW7lxd+w/sZx2Wt+l5Otegdm+bvn71nkqzd956pRg0EIv7sPcdP9/aTJEpsEx3+gluXT4Ws/qhBRHtcFCe4ckhztf+JXRRnvWjEHgqj+s37YH6KU9M9rJ+i/2n9FP50MDxKUbGj9FR8myWPk94Hc1WcHp8c1FVx99D7r/NVmHbpdPiHSS0Vwzqou4Kw9Skk9d7dAb5NWUov5tNHbDwye1dh/bdhfxUihuPDov4TyOq9lUm/fqtuymlT7+tQsQkjxmzIe0Y8vg01nNhH5quowa0c2Yfc1GH09H5i+6MUrXyRi9lyDGsLVYeOAh09/YEu5q0qCP5DNPEfbztn6bBuJCptkyHqu+zcqklRJMUGb1leceWnsXlVb4jzrIwhvVz0LXe8US2BnvUvrkbt3O82Nqsl2L2bK6NH3/I7e3sQjIoerFq6B362U5ZpwvUUMo7jw5+FSgi66sGNMZfcrCpiXP6I8kuWa1sfbWV79PQplJG9ZuNfQ+DpurcYv1H5nZcZjUiC/2iL26OnT6CI7DUaVe+eJCq00MdhNBvO30jpeJmxuA/1B17XHvwX1l4iRW8fm+7aimal4MnCqUc65CGrZQ/+xOJL+1a2ZSUR9/Ozm1ZwV+ffgYdQziWHQvN5FeUKnOtUbVWmVrmy/Hy02lY6VOYHV6mfV/crHTVWJcb9i9VD9NXfk+TC38igisCL7X29FFWks1l5O3LD4C4Nd0tGpV0jzKPl/pJR7c1V1XLcfnrJY+Z0cx4np59j7JZKvF+UqLq0exdjY/Na8/vg4fbr1RQrGeXayEdVeYxj4+h4p/qceXzYyW/wiQs+fZs+zuPZsNNuvqvK88zYNiuOvVt1sGIetuz14NMWfDofD1dJHyRtdIazJ/jdditff5slT705niAg8N50P3+i7r9Rvq5pGkd7NpB6Efmc0pVD+gDiWe8dNxkp96D5iP4ayz195lt7tieMbboH3TIV+PrT1acXBCsZfgdBal4Z3LA+5+AGp4XAqGwdttKSEI+Xhq0gM2WJ7A+urBKEGyEr2FCkbf3roIa0uidQwJ+E1vVY3YT/IBTIn6jgOlGTxq9CgbR3Sfu57q+zfi0mFQ9j4AqeFldQQmbIBVfWcVWRxYOMnhwZP22CYagziSJbsjFjy/+uUJUG2WlLHwFuAQf3rdSEs3ORsbHUAY45MgslG6RrtBAQF+CZiANPUAUHQXI+sow4cwkBPaEEf6KqFVcaQqClL5lsnIWNd4GrWDLp8jZnMUF1liDOkLNm6XrG7fCzoa5IQ33g7OdqJlk+bdu3OIPS0lmGlp+UFXKojSpnoKk6Z9LlXAmMsx8bFjKNUaGK1VxUxMobc8UBgFJtSdXVivtRV5nADfSKwFOFqmYZAh0VZ+yFS1+yjEn1R1YVAkRHqEC0YNwgQDNoc1UnDkAM7u58DiaM6BwBkSNbZZvVyxoYg4vNdsKMcZMzbuR30bdcxiWZmH79ut7i7zdIfY9QcSfngFcEINar3MbueZgjE8rjCjvcR85WAvzRT2RCtV2dvePq7GRDqvG0DYF96EiFHQRqClxaDB+YLsjOiwzFVcm6Gr4FLDg4VAfKdh0dQOvqyk0rnXFmKWQcpqjShMzycMUBlahohkxaHh9nR5s0btCkZJ4Ho4wzqYIuqtoiLE6y+gjGEhisLOBHgi4jZLlmkjXfXkqAazX3LxoGyQ/QV3EsA2GlX0oCOOvjKeO8flVnmOacNYbAVsABssxh/EA+1mMEEfM3VHqXcuCoZIVnki2NI2ehEZykEpPibEPiq3SMbFaLeHPFle+Sgi+rmi+48hVgzhWjJPOMs12tVp0z+nI/lypsPmrxIvgLGXxMv8gsa5hchY0rWnlcLUHVR1oOhCtkwrbqHmfW+ymq6bVXmh5cJYHMtl/neQDhcZIVmLcd5h3JAnd9ao++yxWbNK3NNQyErm64UtqyoPGmBIXPtRzauEY9QGYuZ1XKvRaysXG/lC/Sjr6e8/W8W1xnmhtIluvSt9RS+Igz8aTd8tskpybLsg/E29v3rHX/WoEHOaPlZMTBvYU8RHA3y7GO/mZS8DiyGKOVBB8XFcpGjgTAd3XA8YjhqVD5ALRQjzh71ufxRoAzB8jTdbuUvcjKS0NDv0eyH0HgXWN9nds1ShmLDDySefp9u8l8FHMWtp8X8r2gDQlyb3GFMqJb4DpoGwLDgefn4M1x2uRqh901/IO2xe9zdiIqoKnlOmDeQZU4ZDRqGU/wY7pUXE2MvrPSY3Q8PY/zd9O2VBurV+0CJpztGkRmAcP1fIJsf/BHO5f5oyGZwUHDCgMOl10pkek5y5Ki2iLzOfOjofJzS3jqKuWqdOB3VC1kmYm2R7nQGM9DOTKYlVS8sMEjSjLeTdC/kszxzC/HyxUYcpFFgC8nILghV7vj+QEVIVw/X1dJQ+C38LzSSQncDrKbc6k00F5K9RJU42TcWxIAz3qA0FjaXcmz3SXLK8mqXTFvppdTkR23qegJ9F2WtZ7wKlcPHBW/NQ8xXDRfrO/7DItiLmNeYPrRMtkU3mEYaTqrFrJO5lCuNtcWPuK+qbnIcZExolOUtCPyMVnLEFXKNJZvegyKKyw2RacR/maZpRxN60j0MFtrucC6Dyes5KHIR5EtluZ9PT4tx1KuKrnUsiDTbWrZxXpX0c+iXdGjaM5jea/7L9/rMly1LoE2DPkmV+bTz3rzkgYnzL8mkhg0TS41jJeqDvy0V1quZnrMWk8K5b0aw33O83cQ6z5EXE1AcfVRVOZjfVtX4VOGrq6n5xv/TrFcGUFfMSVhptTLWPeT58+1rGA5k9O4+BtSRSV2tUy3tH5oruUv64VaBkG+dOdr+U789j3UfR1vzRc8L0AmlvhlPmU6RdYx0zDzpchmzh6vd1dS1RSVLiPM00wrWnct4FfIGkfThFH0UeuAJEcYfqIHMYyUHrPH86vGZ0HD+hs8f4BGXVRu0HRllfzLNNku53rBq9aHatViXiKYcdUJfEvgdBPL2C/UJq9oPusy7UpyzMjg+V6qjFiqo9sGXRSyhnW+ENVUeV6TShjhSldItaRKRLSUqqsNiyvnBCEfW3XeajEvxsPyPWhLpZq6J3oiKn3QscXJTNy2tk9EX1vLi67h27gXOZjXkXGvxLbJS92vSDYTPXQtp+S5TD+n57Puhu6+Kc88LVchZ2FjNKRiAnSMQg6WMoLlkoaL5vdCZ84KvWpNN6igy4lrqZIKNTnvpYD5mKsH+FwJFrKqUcx5XA2mBR7jKhV4P4btZ+n53NW2iMwTxXzDlWnCpeCMcHTRwPyyZNiA1uvVvEz+CvQcizn7JtYy6DoVuSNVmkVmVnXClshMkS1aN9GyBdVjIPuJtll/4SqnooeI7ZhHgCHLd9Gto2IOnvN2m5IAyLTOc0rO55lUSGiYiiv1dG2uxgM5wpWJ4FcwtN1iaDoW+SLVP+AvKI8878o4GL+ahsv3Ch0ikyqvhAOxMbnPui+ap7gSiv4m+AT6fjUT3ZP4A7pnoOc/8GQisguyAXMV2zudcg7IeLy4zrIjlHmCq66ybarnE+JpxouWgyw35HtaByntAZlv2hrOLENY3xM4r+dcDedYnuuiMssK1YJ9VI0lecLJb2k3C7lSWWxJNa24qAC70jqHW+inYabnyryh+aSr5aIqv6ntK8xXjl/OPyybNS67ZDOoYh4EbUHfnxe2CeNaZOimj0PsaNE9LJbPNe0j0HNz8Yxf6LfFPCN9RR+LbwhdJDKfsJ6qdXfB52Z7rGMQHtuFnIfdLu0LfoFDR37zXFDIH56D1zolbD7ul5aT3ULea9vtmc7lSGIh6zyZTsBdtwk8czWqxlL7crbvZzIv829rKTqMHsf6t7+pGxZytJz75LdaSVXfDTgEhe208d3cW+m5CvOWU/yW+Q7vk47e2f5Oj2kafSi/seKq3khM5Qop6HssfGgpzcsyB/ARqXF5Mb+Ees7luYdpR9u8DO8WJ9JyVXtDV51fSfUlpeci+KZ0JTr2VTRQGcmBH05sXxk7y0Uei9AB0zDTVHk/F90UcGVdVeuP+lrG+p7F9rfgCGPQ9Mo2eyZ6YJwJ3uU+0xjDB+8AB17pE1kfZc7gI8nigq6lyv35nc/2F+DSBo9lZcIuV5lpSzWd+mWqaYppW63p3dD0Kte1riw00NX9h66h7zOPMgwspeHQkgqABd0wL8h4OSmbKx0yDLktzNP8bq7YHsS7hXxgvybbO1rmFLJIJ5qHG3pbzHqU1odElyB9WRLM1VquSD83/F1K65pcxVrTZFTwLP9eyxTxNWodguQ8V5Fbtdh3gLYxl4zMQv8rbX1tg23MlRl2VBB7ta1tFNBybItNjIo+8BNGc7GJWJ47fr6eZ/X4udIR5htdHQ90AB9z3grahR5b2gPi543mpV7LbXsyh0nCM8tx8Wt5hV+Yq1ryHLJzjsphivWztmxwybsZ8Pygn+Pq81w1jeR3XugXhY6v5Snoar4h5wv5bJW2HPe3K3aTzKX52i9S2Jaq9D+IrcKws1Wwxt/aLtLPMt7CrPTddApZK7KyWfrRdX8xT4k8rftcyV3pAgbwHUKHa1jCa+vfRYUk2UFritWhDxZQUTGd3XgK07YqR8eHXFjHUtvnDam4oNH17t8o6ewne2c5J7sLrNYO0h3DPTIOjfTPGk9R7z3e9ae92eBdo0dfgnX3kCEQD7Pp5H8hED8JgTDNAqUfJQIC6PrTIyB298+6DSKTtB1zXRqJZ3R4KFbtfASrE6UYTBXIKiFppbyyKvsvKb1yGOas+d1AW+D7ua89ebBesAIkz3ThpbDYAsSKBWqZB8pt52hXZVynEyvDKG8DrQU1obHSU284vJqA5+uKvSBKSvvInkQchTHCSgGsULGeUF8yOO8FWPlJI12jO3KVBY23KhYUa4yeKRZU1xTNC+WYeLUeVjy0Y+3hbJja+5WxxzXgVUsLJSqgyZL2LR4AXf+YPSIJNFG2sAzx+sYmr2Tz6gB7522Jhmg4hVeVg3d5/6EuW3zsOYUXqn6l2CIiSxSr52QtwUvBGryfwsMGy5L3psKeMiv2FEmt55Xsy6N0v0e8h5neF2nB++WwBsh7e9nilZDVIVhx2gsD7Zu+E+ka6mivmsOLKhYjr/ZjZctmDxdKZ6Hus+ztBc+7IysPDfFWindfrBNe1YM1NBLLDG2LJ9uUPb1CXmGGttuXequZknrbrp9eonRSDi9muRcaSmUExT5hXJLLhvYLHPniPXaBO45EKL2s8BCFDBvRjNum1LSPHfEstl22LtgjCKuLLaGs0J55bzHUUE3bWkNvZ1KXlvdbItzDAmzYvNMsafFcCxZeIll1tWXVLxT6yxFxQuPOZRWULAZdL73qsGUFOsfqF68wsEauV6ra+K1XNZi2DV2z39pY1SB48r5UNCZeATV0jVlbr26wV5FX19hL2eCVYHhexDMc21IXm+iVPYTwMsCr2dbePOxPJ7V74blm3DBvjWSVuT4SD39h2eWxrDIEsqLDe6wljo6ygIeUPRWZro1s6Bq6GbWHsWsvtefwClzQ5vr9RM9SXznoWprOOTJBVi2V9poCpvCkNHhFqBWAN/CsWvEqRsCeXEuPgT3GqJfOnkguhRZyjWWfhHcQjIq+OZBHrUac835z9TuL69Hmd1Mfq+Z517iZGHOy0BCBoFecIuzVxjJTav6H3A7kADwAEvnT0NEkSteph5cU3sAq47sFmArturzaLpFBHEECr65421DTGHPBR7fGTOv4ZHc7qcObY5j3P6859m0GUN4NF2+km7/UIiN9bze36/BGGVD/WY0yamdM+ijqwQCgSXRg42wvARzUPkPFjfn/DLSf4cu1div3HNxEY4z9gTbaVm2BaJ0yZ3RJ8x6RBuY92zOK5v38aqrys8cm9F2T9AKrsZII0HWkLn4PSI+7YU/sKu19v0z7F9045G8j4e0sHQZGovIR9csrE+52drPKNnaz0s+pP6JGgHlsOh9Po2Ay/WNVip3JpbIP51WMcMK547N31Svs42diqqiG8mG0Ckb/Z1UrsF/lEEqFjPJddYqXIP+gGsV8OB7Gs947en03CxV9RL3iWa2iU/uDuX0LnP2BasWW6/cFG1RaqraZr+9lre51o9XZLCNUJHoNpr3vV+OyqjmCstMG3LUxgkeRsISK+AhQIAUm9oNqDFeoH+AceftRDPcb/6V3vQ+fd1853i01dHgtoiDMT6JI/GS/6y2JeaCKQ6f2x3NNFNj/Q/WIl6gS/nSe/KAezZPp/WHrDu0jgIMqEkON4eEgHm6hfB8VTBezqCCDH88oA00UyJnO5nfTeHrfGzfWV8+2NZENEhreD6qz2XRJp/3xNBrJpfNkXDzwc3Vkh1S2rm+KiXGvPxyjYHXMvdin8wx6j3dl74arZP5943cIkjtyuWeEnO+aAvlE7hUulx2KdJ9pS05Jo/PeLB5qIPfyxWz4jHS/zaZPyWNBt68g0tlwTHT/tI1cTXv/MQ9ZdXVovY70Fo+FKXgo4rNtx3Td58S3df21xGe8ivjcf0V74/4zwvsaBN86v5PmDkNj9utorADI/yjsN1FYch8/IzHHsf98AnNeR2AlPP7LKMx6OxL78Xz2BPL/eApz/0dh/4TCTt6Owvp7Kaz3kPz5RHb8OiIrIPJfRmNvR2KD55pY0PwEetjJ6+irKMX/6c1M4+f0tXZy7Rqbv0mG1VAJfrMs81uS2kvaLr5AyOplG+08TJP7l/dwt7ff8PaX9ZLOc1+Max8Xztm/54fXfuTENY+Oj1/zFeZAgcnLMMQMWyLpLdn79HXsXe6QdCj+LndN2uHvrevv60Y6/e06Sgdb/rw5Y7/9HFJ5HZGts2MORmVFvfVdKtu8/ltmEaGsgs62qGxNdOHWpPLbiGzWe/i9VKZlqLEbd/Mf8xfLuB9nfrEN82g3T8w8MX7v/OKcOL/lCx94bjGN1/H9ujDwp+f797JO1qJ0g/Pbi+Es+b2cXzB6EdNxoKWxV66NHX7CKSOAdwhv6/qfRHgbEdS7wYGfkfBeuTK2AaVPbzA/p7zNf7+iwtfQ33a83bPQgs+gXa8eiDiGs8efU9oLQgoB7s2Qwvvp/fDLRsDgPll0yN1q18kIG1EbruPshn8a1k7Q1rFpHDSYsETXi/JK/k3Qzr8KztoX8bPNgvv3q1VFIpGxQ5fvE7jl2s/2oDLsZ0kqx9gw5yPQwIt49kPRwN8Hcjn7yAI7j9OVhh444FLsbDta9If/eZz35sP/lFloz3ZS2diEZ6ORt6CrU+eo8mq6Oj45Mg4pXKJ/m672D6aBUjE45DRgVY5OnyHrJZuWH3oDXGDqc84AGNl/DpD48/f7Uzv28UF3K4/W6TB/EM5fs3k5r3waGK+E7w7fKnj35Mh6FSWcnhx2p/Kh+cr4tui9DcUtG26XXv65Fbnf4W1++bnDe7+W8W/C1z7Furz5yvi1d/dx/TMC+lvP63sT0K4Z86YLJ4dJRkX8+t2wN0ii6f1LpqePlODG+9n7tefZ8XGsrNgOUE86PfdUd+l4df+4j+sd3tPD7tQbyz4q+tzEeb9mmM1gcLzeJvf5NrF/s3Usaitvbp372Ltxx71J5aGfGgldM/sTyaxv2jTy3AEs301Rtu3ns6S9NUXaFatQiAtz5tQq95Y8DGGOHj8dWTawfUPMReLuwxW2blJBNfa7S1x3rtPbY6+B7aaq5iBtGPQbBcNQQM7sy/YssZ+d+SgMJwWkrh9RZlglhr1Buou+5Y63dndeZ2vu2WG5sfA3SfqGt/n7f31rvKC2sr59vbjdKhzFlPuhiPfUcIt8TU28NhkJ7+Di4Wdm0+l8zxPFUivNEndqOhhut8J3B0mPndNyQ79A9vdQrvx/">Open interactive diagram to zoom in ↗</a></sub>
</p>

### CI/CD and GitOps

GitHub Actions validates changes and publishes container images. Argo CD continuously reconciles the Kubernetes environment with the desired state stored in Git.

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="docs/images/cicd-gitops-dark.png">
    <source media="(prefers-color-scheme: light)" srcset="docs/images/cicd-gitops-light.png">
    <img alt="Personal Finance CI/CD and GitOps" src="docs/images/cicd-gitops-light.png" width="100%">
  </picture>
</p>

Both diagrams provide a high-level overview of the system.

📖 [Architecture Documentation](docs/architecture.md) — detailed infrastructure, networking, workload identities, database migrations, monitoring, and delivery flows.

## 🛠️ Technology Stack

| Area | Technologies |
| --- | --- |
| ☁️ Cloud Infrastructure | Microsoft Azure, AKS, Virtual Network, Private DNS, Key Vault |
| 🏗️ Infrastructure as Code | Terraform, reusable modules, remote state |
| 📦 Containerization | Docker, Docker Compose, multi-stage builds |
| ☸️ Orchestration | Kubernetes, Helm, Kind |
| ⚙️ CI/CD | GitHub Actions, GitHub Container Registry |
| 🔄 GitOps | Argo CD |
| 🌐 Networking and TLS | Traefik, Azure Load Balancer, cert-manager, Let's Encrypt |
| 🗄️ Database | PostgreSQL, Azure Database for PostgreSQL Flexible Server, Prisma |
| 🔒 Security | Trivy, npm audit, Dependabot, Azure Workload Identity |
| 📊 Observability | Prometheus, Grafana, Alertmanager, Node Exporter, kube-state-metrics, PostgreSQL Exporter |
| 🧪 Testing | Vitest, Playwright, k6 |

## ⚙️ CI/CD and GitOps

GitHub Actions automates application validation, container image publication, and GitOps-based delivery through Argo CD.

- **Selective builds** — component-specific change detection prevents unnecessary container builds.
- **Automated validation** — application tests, Helm validation, and vulnerability scanning.
- **GitOps delivery** — commit-specific image tags and automated pull requests.
- **Pipeline optimization** — concurrency control and GitOps loop prevention.
- **Ordered deployments** — database migrations coordinated through Argo CD sync waves.
- **Continuous reconciliation** — automated synchronization, self-healing, and resource pruning where enabled.

Unchanged components retain their existing image versions, avoiding unnecessary builds and deployments.

📖 [GitOps and CI/CD](docs/gitops.md) — workflow details, security gates, optimization results, and rollback limitations.

## 🔒 Security

- **Vulnerability management** — mandatory dependency and container vulnerability checks, daily scheduled image scanning, and remediation of vulnerable dependencies inherited from the original application.
- **Container hardening** — non-root backend and migration containers.
- **Private networking** — PostgreSQL connectivity without a public database endpoint.
- **Secret management** — Azure Key Vault integration through the Secrets Store CSI Driver.
- **Least-privilege access** — dedicated workload identities with secret-level permissions and separate database roles for application operations and schema migrations.
- **Encrypted traffic** — HTTPS termination with automated certificate management.
- **Repository protection** — branch protection and mandatory pull request validation.

## 📈 Monitoring and Reliability

- **Metrics collection** — Prometheus with persistent storage and seven-day retention.
- **Visualization** — Grafana dashboards for application, database, and infrastructure monitoring.
- **Alerting** — Alertmanager integration with Telegram notifications.
- **Application health** — Kubernetes startup, readiness, and liveness probes, plus database readiness checks before migration execution.
- **Autoscaling** — Horizontal Pod Autoscaler with automatic backend scaling.
- **Database protection** — managed PostgreSQL backups with seven-day retention.

Load testing validated backend performance and automatic scaling in both local Kubernetes and Azure environments.

📖 [Load Testing and Autoscaling](docs/load-testing.md) — test scenarios, performance results, scaling behavior, and limitations.

## 🚀 Deployment

The project supports three deployment environments:

| Environment | Purpose |
| --- | --- |
| Docker Compose | Local development and container integration |
| Kind | Local Kubernetes validation |
| Azure Kubernetes Service | Cloud infrastructure and GitOps deployment |

### Docker Compose

**1. Create the local environment configuration:**

```bash
cp .env.example .env
```

**2. Configure the required environment variables in `.env`, then start the application:**

```bash
docker compose up --build -d
```

### Kubernetes and Azure

- [**Local Kubernetes Deployment Guide**](docs/local-kubernetes.md) — local cluster setup and application validation.
- [**Azure Deployment Guide**](docs/azure-deployment.md) — infrastructure provisioning and cloud deployment.

> Azure deployment requires environment-specific configuration, initial GitOps bootstrapping, and monitoring setup.

## 📂 Repository Structure

```text
.
├── .github/
│   └── workflows/          # CI/CD and security scanning
├── client/                 # Frontend application
├── server/                 # Backend and database migrations
├── helm/                   # Application and infrastructure configuration
├── infrastructure/
│   ├── argocd/             # GitOps applications
│   ├── azure/              # Certificate resources
│   └── terraform/          # Azure infrastructure as code
├── tests/
│   └── load/               # k6 load testing
├── docs/                   # Technical documentation
└── compose.yaml            # Local container deployment
```

## 📚 Documentation

| Document | Description |
| --- | --- |
| [Architecture](docs/architecture.md) | Infrastructure, CI/CD, and monitoring diagrams |
| [GitOps and CI/CD](docs/gitops.md) | Delivery automation, security gates, and pipeline optimization |
| [Azure Deployment](docs/azure-deployment.md) | Terraform provisioning and cloud deployment |
| [Local Kubernetes Deployment](docs/local-kubernetes.md) | Local Kubernetes environment setup |
| [Load Testing and Autoscaling](docs/load-testing.md) | Performance measurements and scaling validation |
| [Troubleshooting](docs/troubleshooting.md) | Technical issues, investigations, and verified resolutions |
| [Alertmanager Configuration Example](docs/examples/alertmanager-config.yaml) | Telegram notification configuration template |

The Alertmanager configuration example requires a valid Telegram chat ID before use.

## Infrastructure Trade-offs

The Azure environment is designed as a **cost-conscious portfolio implementation using production-oriented practices.**

- **Cluster availability** — single-node AKS configuration rather than a highly available cluster.
- **Database availability** — burstable PostgreSQL instance without high availability.
- **Disaster recovery** — managed database backups are configured, but full Point-in-Time Recovery (PITR) validation remains incomplete due to Azure resource limitations.
- **Rollback validation** — Git-based rollback was validated before CI/CD optimization and requires revalidation with the optimized pipeline.
- **Scheduled security scanning** — validated through manual execution; automatic scheduled execution has not been independently validated.
- **Performance testing** — validates selected workloads rather than maximum production capacity.

## 👤 Author & Attribution

**Daniil Shpak**

DevOps | Cloud Infrastructure | Automation

[![GitHub](https://img.shields.io/badge/GitHub-181717?style=flat-square&logo=github&logoColor=white)](https://github.com/daniilshpak)

Based on the original [Personal Finance App](https://github.com/Arquid/personal-finance-app).

The original application provides the business functionality. This repository extends it with **DevOps infrastructure, deployment automation, security improvements, observability, and operational documentation.**

See [LICENSE](LICENSE) for licensing information.
