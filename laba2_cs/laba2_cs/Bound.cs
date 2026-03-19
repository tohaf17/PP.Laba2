using System;
using System.Collections.Generic;
using System.Text;

namespace laba2_cs
{
    class Bound
    {
        public int StartIndex { get; set; }
        public int FinishIndex { get; set; }
        public Bound(int startIndex, int finishIndex)
        {
            StartIndex = startIndex;
            FinishIndex = finishIndex;
        }

        
    }
}
